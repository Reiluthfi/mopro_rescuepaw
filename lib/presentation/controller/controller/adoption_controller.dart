import 'package:flutter/foundation.dart';
import '../../../domain/model/adoption_model.dart';
import '../../../domain/model/user_model.dart';
import 'notification_controller.dart';

class AdoptionController extends ChangeNotifier {
  final List<AdoptionAnimalModel> _animals = [
    const AdoptionAnimalModel(
      id: 'adopt_1',
      namaHewan: 'Mochi',
      jenisHewan: 'Kucing',
      usia: '5 Bulan',
      deskripsi:
          'Kucing domestik sehat, sudah vaksin pertama, aktif dan ramah dengan manusia.',
      lokasi: 'Bojongsoang, Kab. Bandung',
      fotoPath: '',
      relawanId: 'u_relawan_1',
      relawanNama: 'Rosa Ardila',
      relawanKontak: '081298765432',
    ),
    const AdoptionAnimalModel(
      id: 'adopt_2',
      namaHewan: 'Bruno',
      jenisHewan: 'Anjing',
      usia: '1 Tahun',
      deskripsi:
          'Anjing lokal hasil penyelamatan area Buah Batu, sudah steril dan patuh perintah dasar.',
      lokasi: 'Buah Batu, Kota Bandung',
      fotoPath: '',
      relawanId: 'u_relawan_1',
      relawanNama: 'Rosa Ardila',
      relawanKontak: '081298765432',
    ),
  ];

  final List<AdoptionRequestModel> _requests = [];

  List<AdoptionAnimalModel> get allAnimals => List.unmodifiable(_animals);
  List<AdoptionRequestModel> get allRequests => List.unmodifiable(_requests);

  /// M8: Filter katalog adopsi berdasarkan jenis, usia, dan lokasi
  List<AdoptionAnimalModel> filterCatalog({
    String jenis = 'Semua',
    String usiaKeyword = '',
    String lokasiKeyword = '',
    bool onlyAvailable = true,
  }) {
    final uQuery = usiaKeyword.trim().toLowerCase();
    final lQuery = lokasiKeyword.trim().toLowerCase();

    return _animals.where((a) {
      if (onlyAvailable && a.sudahDiadopsi) return false;

      final matchJenis = jenis == 'Semua' ||
          a.jenisHewan.toLowerCase() == jenis.toLowerCase();
      final matchUsia =
          uQuery.isEmpty || a.usia.toLowerCase().contains(uQuery);
      final matchLokasi =
          lQuery.isEmpty || a.lokasi.toLowerCase().contains(lQuery);

      return matchJenis && matchUsia && matchLokasi;
    }).toList();
  }

  /// M8: Relawan menambahkan hewan siap adopsi ke katalog
  String? addAnimal({
    required UserModel relawan,
    required String namaHewan,
    required String jenisHewan,
    required String usia,
    required String deskripsi,
    required String lokasi,
    String fotoPath = '',
  }) {
    if (relawan.role != UserRole.relawan) {
      return 'Hanya Relawan yang dapat menambahkan entri ke katalog adopsi.';
    }
    if (namaHewan.trim().isEmpty ||
        jenisHewan.trim().isEmpty ||
        deskripsi.trim().isEmpty ||
        lokasi.trim().isEmpty) {
      return 'Nama hewan, jenis, deskripsi, dan lokasi wajib diisi.';
    }

    final newEntry = AdoptionAnimalModel(
      id: 'adopt_${DateTime.now().millisecondsSinceEpoch}',
      namaHewan: namaHewan.trim(),
      jenisHewan: jenisHewan.trim(),
      usia: usia.trim().isEmpty ? 'Tidak diketahui' : usia.trim(),
      deskripsi: deskripsi.trim(),
      lokasi: lokasi.trim(),
      fotoPath: fotoPath.trim(),
      relawanId: relawan.id,
      relawanNama: relawan.nama,
      relawanKontak: relawan.nomorKontak,
    );

    _animals.insert(0, newEntry);
    notifyListeners();
    return null;
  }

  /// M9: Calon Adopter mengajukan permohonan adopsi
  String? submitAdoptionRequest({
    required AdoptionAnimalModel animal,
    required UserModel adopter,
    required String alasanAdopsi,
    required NotificationController notifController,
  }) {
    if (adopter.role != UserRole.adopter) {
      return 'Hanya akun Calon Adopter yang dapat mengajukan permohonan adopsi.';
    }
    if (animal.sudahDiadopsi) {
      return 'Hewan ini sudah berstatus diadopsi.';
    }
    if (alasanAdopsi.trim().isEmpty) {
      return 'Alasan dan kesiapan adopsi wajib diisi.';
    }

    final alreadyApplied = _requests.any(
      (req) =>
          req.animalId == animal.id &&
          req.adopterId == adopter.id &&
          req.status == AdoptionRequestStatus.menunggu,
    );
    if (alreadyApplied) {
      return 'Anda sudah memiliki pengajuan yang sedang ditinjau untuk ${animal.namaHewan}.';
    }

    final req = AdoptionRequestModel(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      animalId: animal.id,
      animalNama: animal.namaHewan,
      adopterId: adopter.id,
      adopterNama: adopter.nama,
      adopterKontak: adopter.nomorKontak,
      adopterDomisili: adopter.domisili ?? '-',
      alasanAdopsi: alasanAdopsi.trim(),
      waktuPengajuan: DateTime.now(),
      status: AdoptionRequestStatus.menunggu,
    );

    _requests.insert(0, req);
    notifyListeners();

    // M6: Notifikasi pengajuan baru ke relawan pemilik entri katalog
    notifController.pushNotification(
      targetUserId: animal.relawanId,
      judul: 'Pengajuan Adopsi Baru: ${animal.namaHewan}',
      pesan:
          '${adopter.nama} (${adopter.domisili ?? 'Calon Adopter'}) mengajukan adopsi untuk ${animal.namaHewan}.',
    );

    return null;
  }

  /// M9 & M6: Relawan menyetujui atau menolak permohonan adopsi + kirim notifikasi ke calon adopter
  String? decideAdoptionRequest({
    required String requestId,
    required UserModel relawan,
    required bool approve,
    required NotificationController notifController,
  }) {
    final reqIdx = _requests.indexWhere((r) => r.id == requestId);
    if (reqIdx == -1) return 'Data pengajuan tidak ditemukan.';

    final req = _requests[reqIdx];
    final animalIdx = _animals.indexWhere((a) => a.id == req.animalId);
    if (animalIdx == -1) return 'Data hewan tidak ditemukan.';

    final animal = _animals[animalIdx];
    if (animal.relawanId != relawan.id) {
      return 'Hanya relawan pengelola entri ini yang dapat memproses pengajuan.';
    }

    final nextStatus = approve
        ? AdoptionRequestStatus.disetujui
        : AdoptionRequestStatus.ditolak;
    _requests[reqIdx] = req.copyWith(status: nextStatus);

    if (approve) {
      _animals[animalIdx] = animal.copyWith(sudahDiadopsi: true);
    }

    notifyListeners();

    // M6 & Section 3.1.C: Notifikasi keputusan ke calon adopter
    notifController.pushNotification(
      targetUserId: req.adopterId,
      judul: approve
          ? 'Pengajuan Adopsi Disetujui (${animal.namaHewan})'
          : 'Pengajuan Adopsi Ditolak (${animal.namaHewan})',
      pesan: approve
          ? 'Selamat! Pengajuan adopsi ${animal.namaHewan} disetujui oleh ${relawan.nama}. Silakan hubungi relawan (${animal.relawanKontak}) untuk mengatur serah-terima di luar aplikasi.'
          : 'Mohon maaf, pengajuan adopsi Anda untuk ${animal.namaHewan} belum dapat disetujui.',
    );

    return null;
  }

  AdoptionRequestModel? latestRequestFor(String animalId, String adopterId) {
    return _requests
        .where((r) => r.animalId == animalId && r.adopterId == adopterId)
        .firstOrNull;
  }
}