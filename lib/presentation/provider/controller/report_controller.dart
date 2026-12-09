import 'package:flutter/foundation.dart';
import '../../../domain/model/report_model.dart';
import '../../../domain/model/user_model.dart';
import 'notification_controller.dart';

class ReportController extends ChangeNotifier {
  final List<ReportModel> _reports = [
    ReportModel(
      id: 'rep_101',
      pelaporId: 'u_pelapor_1',
      pelaporNama: 'Reiluthfi Wienarya',
      jenisHewan: 'Kucing',
      kondisi: 'Terluka',
      deskripsi:
          'Anak kucing oranye pincang di kaki belakang kanan, terlihat lemas di dekat pos satpam.',
      fotoPath: '',
      lokasiTeks: 'Gerbang Utama Telkom University, Bojongsoang',
      latitude: -6.9730,
      longitude: 107.6303,
      waktuLapor: DateTime.now().subtract(const Duration(hours: 2)),
      status: ReportStatus.menunggu,
    ),
    ReportModel(
      id: 'rep_102',
      pelaporId: 'u_pelapor_1',
      pelaporNama: 'Reiluthfi Wienarya',
      jenisHewan: 'Anjing',
      kondisi: 'Terlantar',
      deskripsi:
          'Anjing lokal ukuran sedang tanpa kalung berkeliaran di area parkir ruko.',
      fotoPath: '',
      lokasiTeks: 'Jl. Telekomunikasi No. 1, Buah Batu',
      latitude: -6.9685,
      longitude: 107.6281,
      waktuLapor: DateTime.now().subtract(const Duration(days: 1)),
      status: ReportStatus.diproses,
      penanggungJawabId: 'u_relawan_1',
      penanggungJawabNama: 'Rosa Ardila',
    ),
  ];

  List<ReportModel> get allReports => List.unmodifiable(_reports);

  /// Daftar laporan sesuai peran (M4 & M11):
  /// - Pelapor melihat laporan yang dibuatnya
  /// - Relawan melihat semua laporan
  List<ReportModel> accessibleReports(UserModel user) {
    if (user.role == UserRole.pelapor) {
      return _reports.where((r) => r.pelaporId == user.id).toList();
    }
    return List.unmodifiable(_reports);
  }

  /// Pencarian & filter multi-kriteria (M10)
  List<ReportModel> filterReports({
    required UserModel user,
    String keyword = '',
    String? jenisHewan,
    ReportStatus? status,
    String? lokasiKeyword,
  }) {
    final base = accessibleReports(user);
    final q = keyword.trim().toLowerCase();
    final lok = (lokasiKeyword ?? '').trim().toLowerCase();

    return base.where((r) {
      final matchesKeyword = q.isEmpty ||
          r.jenisHewan.toLowerCase().contains(q) ||
          r.kondisi.toLowerCase().contains(q) ||
          r.deskripsi.toLowerCase().contains(q) ||
          r.lokasiTeks.toLowerCase().contains(q);

      final matchesJenis = jenisHewan == null ||
          jenisHewan == 'Semua' ||
          r.jenisHewan.toLowerCase() == jenisHewan.toLowerCase();

      final matchesStatus = status == null || r.status == status;

      final matchesLokasi =
          lok.isEmpty || r.lokasiTeks.toLowerCase().contains(lok);

      return matchesKeyword && matchesJenis && matchesStatus && matchesLokasi;
    }).toList();
  }

  /// M2: Membuat laporan hewan terlantar dengan validasi isian wajib
  String? createReport({
    required UserModel pelapor,
    required String jenisHewan,
    required String kondisi,
    required String deskripsi,
    required String fotoPath,
    required String lokasiTeks,
    required double? latitude,
    required double? longitude,
    required NotificationController notifController,
  }) {
    if (pelapor.role != UserRole.pelapor) {
      return 'Hanya akun dengan peran Pelapor yang dapat membuat laporan.';
    }
    if (jenisHewan.trim().isEmpty) {
      return 'Jenis hewan wajib dipilih.';
    }
    if (kondisi.trim().isEmpty) {
      return 'Kondisi hewan wajib dipilih.';
    }
    if (deskripsi.trim().isEmpty) {
      return 'Deskripsi kondisi dan ciri hewan wajib diisi.';
    }
    if (fotoPath.trim().isEmpty) {
      return 'Foto bukti hewan wajib dilampirkan (kamera atau galeri).';
    }
    if (lokasiTeks.trim().isEmpty || latitude == null || longitude == null) {
      return 'Titik lokasi pada peta wajib ditandai.';
    }

    final newReport = ReportModel(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      pelaporId: pelapor.id,
      pelaporNama: pelapor.nama,
      jenisHewan: jenisHewan.trim(),
      kondisi: kondisi.trim(),
      deskripsi: deskripsi.trim(),
      fotoPath: fotoPath.trim(),
      lokasiTeks: lokasiTeks.trim(),
      latitude: latitude,
      longitude: longitude,
      waktuLapor: DateTime.now(),
      status: ReportStatus.menunggu,
    );

    _reports.insert(0, newReport);
    notifyListeners();

    // M6: Notifikasi laporan baru untuk semua relawan
    notifController.pushNotification(
      targetUserId: 'ALL_RELAWAN',
      judul: 'Laporan Baru: ${newReport.jenisHewan} (${newReport.kondisi})',
      pesan:
          'Ditemukan di ${newReport.lokasiTeks}. Segera tinjau dan ambil laporan jika berada di area layanan Anda.',
    );

    return null;
  }

  /// M5: Relawan mengambil laporan berstatus Menunggu & menjadi penanggung jawab tunggal
  String? claimReport({
    required String reportId,
    required UserModel relawan,
    required NotificationController notifController,
  }) {
    if (relawan.role != UserRole.relawan) {
      return 'Hanya Relawan yang dapat mengambil laporan.';
    }

    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return 'Laporan tidak ditemukan.';

    final report = _reports[idx];
    if (report.status != ReportStatus.menunggu ||
        report.penanggungJawabId != null) {
      return 'Laporan ini sudah diambil oleh relawan lain (${report.penanggungJawabNama ?? 'Penanggung Jawab'}).';
    }

    final updated = report.copyWith(
      status: ReportStatus.diproses,
      penanggungJawabId: relawan.id,
      penanggungJawabNama: relawan.nama,
    );
    _reports[idx] = updated;
    notifyListeners();

    // M6: Notifikasi perubahan status ke pelapor
    notifController.pushNotification(
      targetUserId: report.pelaporId,
      judul: 'Laporan Diproses',
      pesan:
          'Laporan ${report.jenisHewan} Anda telah diambil oleh relawan ${relawan.nama} dan berstatus Diproses.',
    );

    return null;
  }

  /// M5: Hanya relawan penanggung jawab yang dapat memperbarui status menjadi Selesai
  String? updateReportStatus({
    required String reportId,
    required UserModel relawan,
    required ReportStatus newStatus,
    required NotificationController notifController,
  }) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return 'Laporan tidak ditemukan.';

    final report = _reports[idx];
    if (report.penanggungJawabId != relawan.id) {
      return 'Akses ditolak: Hanya relawan penanggung jawab (${report.penanggungJawabNama}) yang dapat memperbarui status laporan ini.';
    }

    final updated = report.copyWith(status: newStatus);
    _reports[idx] = updated;
    notifyListeners();

    // M6: Notifikasi perubahan status ke pelapor
    notifController.pushNotification(
      targetUserId: report.pelaporId,
      judul: 'Status Laporan: ${newStatus.label}',
      pesan:
          'Status laporan ${report.jenisHewan} Anda telah diperbarui menjadi ${newStatus.label} oleh ${relawan.nama}.',
    );

    return null;
  }
}