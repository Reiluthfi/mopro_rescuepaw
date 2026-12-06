// lib/model/adoption_model.dart
enum AdoptionRequestStatus { menunggu, disetujui, ditolak }

extension AdoptionRequestStatusExt on AdoptionRequestStatus {
  String get label {
    switch (this) {
      case AdoptionRequestStatus.menunggu:
        return 'Menunggu Tinjauan';
      case AdoptionRequestStatus.disetujui:
        return 'Disetujui';
      case AdoptionRequestStatus.ditolak:
        return 'Ditolak';
    }
  }
}

class AdoptionAnimalModel {
  final String id;
  final String namaHewan;
  final String jenisHewan; // Kucing, Anjing, Lainnya
  final String usia; // Contoh: "4 Bulan", "1 Tahun", "Tidak diketahui"
  final String deskripsi;
  final String lokasi;
  final String fotoPath;
  final String relawanId;
  final String relawanNama;
  final String relawanKontak;
  final bool sudahDiadopsi;

  const AdoptionAnimalModel({
    required this.id,
    required this.namaHewan,
    required this.jenisHewan,
    required this.usia,
    required this.deskripsi,
    required this.lokasi,
    required this.fotoPath,
    required this.relawanId,
    required this.relawanNama,
    required this.relawanKontak,
    this.sudahDiadopsi = false,
  });

  AdoptionAnimalModel copyWith({bool? sudahDiadopsi}) {
    return AdoptionAnimalModel(
      id: id,
      namaHewan: namaHewan,
      jenisHewan: jenisHewan,
      usia: usia,
      deskripsi: deskripsi,
      lokasi: lokasi,
      fotoPath: fotoPath,
      relawanId: relawanId,
      relawanNama: relawanNama,
      relawanKontak: relawanKontak,
      sudahDiadopsi: sudahDiadopsi ?? this.sudahDiadopsi,
    );
  }
}

class AdoptionRequestModel {
  final String id;
  final String animalId;
  final String animalNama;
  final String adopterId;
  final String adopterNama;
  final String adopterKontak;
  final String adopterDomisili;
  final String alasanAdopsi;
  final DateTime waktuPengajuan;
  final AdoptionRequestStatus status;

  const AdoptionRequestModel({
    required this.id,
    required this.animalId,
    required this.animalNama,
    required this.adopterId,
    required this.adopterNama,
    required this.adopterKontak,
    required this.adopterDomisili,
    required this.alasanAdopsi,
    required this.waktuPengajuan,
    this.status = AdoptionRequestStatus.menunggu,
  });

  AdoptionRequestModel copyWith({AdoptionRequestStatus? status}) {
    return AdoptionRequestModel(
      id: id,
      animalId: animalId,
      animalNama: animalNama,
      adopterId: adopterId,
      adopterNama: adopterNama,
      adopterKontak: adopterKontak,
      adopterDomisili: adopterDomisili,
      alasanAdopsi: alasanAdopsi,
      waktuPengajuan: waktuPengajuan,
      status: status ?? this.status,
    );
  }
}