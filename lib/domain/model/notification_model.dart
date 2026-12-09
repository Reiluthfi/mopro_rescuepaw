// lib/model/notification_model.dart
class AppNotificationModel {
  final String id;
  final String targetUserId; // User ID spesifik atau 'ALL_RELAWAN'
  final String judul;
  final String pesan;
  final DateTime waktu;
  final bool isRead;

  const AppNotificationModel({
    required this.id,
    required this.targetUserId,
    required this.judul,
    required this.pesan,
    required this.waktu,
    this.isRead = false,
  });

  AppNotificationModel copyWith({bool? isRead}) {
    return AppNotificationModel(
      id: id,
      targetUserId: targetUserId,
      judul: judul,
      pesan: pesan,
      waktu: waktu,
      isRead: isRead ?? this.isRead,
    );
  }
}