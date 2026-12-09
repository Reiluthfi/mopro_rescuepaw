enum ReportStatus { menunggu, diproses, selesai }

extension ReportStatusExt on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.menunggu:
        return 'Menunggu';
      case ReportStatus.diproses:
        return 'Diproses';
      case ReportStatus.selesai:
        return 'Selesai';
    }
  }
}

class ReportModel {
  final String id;
  final String pelaporId;
  final String pelaporNama;
  final String jenisHewan; // Kucing, Anjing, Lainnya
  final String kondisi; // Terluka, Sakit, Terlantar, Sehat
  final String deskripsi;
  final String fotoPath; // Path lokal atau URL
  final String lokasiTeks;
  final double latitude;
  final double longitude;
  final DateTime waktuLapor;
  final ReportStatus status;
  final String? penanggungJawabId;
  final String? penanggungJawabNama;

  const ReportModel({
    required this.id,
    required this.pelaporId,
    required this.pelaporNama,
    required this.jenisHewan,
    required this.kondisi,
    required this.deskripsi,
    required this.fotoPath,
    required this.lokasiTeks,
    required this.latitude,
    required this.longitude,
    required this.waktuLapor,
    this.status = ReportStatus.menunggu,
    this.penanggungJawabId,
    this.penanggungJawabNama,
  });

  ReportModel copyWith({
    ReportStatus? status,
    String? penanggungJawabId,
    String? penanggungJawabNama,
  }) {
    return ReportModel(
      id: id,
      pelaporId: pelaporId,
      pelaporNama: pelaporNama,
      jenisHewan: jenisHewan,
      kondisi: kondisi,
      deskripsi: deskripsi,
      fotoPath: fotoPath,
      lokasiTeks: lokasiTeks,
      latitude: latitude,
      longitude: longitude,
      waktuLapor: waktuLapor,
      status: status ?? this.status,
      penanggungJawabId: penanggungJawabId ?? this.penanggungJawabId,
      penanggungJawabNama: penanggungJawabNama ?? this.penanggungJawabNama,
    );
  }
}