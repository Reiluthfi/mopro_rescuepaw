import 'package:flutter/foundation.dart';
import '../../../domain/model/notification_model.dart';
import '../../../domain/model/user_model.dart';

class NotificationController extends ChangeNotifier {
  final List<AppNotificationModel> _notifications = [
    AppNotificationModel(
      id: 'notif_seed_1',
      targetUserId: 'ALL_RELAWAN',
      judul: 'Laporan Baru: Kucing (Terluka)',
      pesan:
          'Ditemukan di Gerbang Utama Telkom University, Bojongsoang. Segera tinjau dan ambil laporan jika berada di area layanan Anda.',
      waktu: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotificationModel(
      id: 'notif_seed_2',
      targetUserId: 'u_pelapor_1',
      judul: 'Laporan Diproses',
      pesan:
          'Laporan Anjing Anda telah diambil oleh relawan Rosa Ardila dan berstatus Diproses.',
      waktu: DateTime.now().subtract(const Duration(hours: 20)),
    ),
  ];

  /// Mengambil daftar notifikasi yang relevan untuk pengguna yang sedang login
  List<AppNotificationModel> notificationsForUser(UserModel user) {
    return _notifications.where((n) {
      if (n.targetUserId == user.id) return true;
      if (user.role == UserRole.relawan && n.targetUserId == 'ALL_RELAWAN') {
        return true;
      }
      return false;
    }).toList();
  }

  /// Jumlah notifikasi belum dibaca untuk badge di navigation bar
  int unreadCountForUser(UserModel user) {
    return notificationsForUser(user).where((n) => !n.isRead).length;
  }

  /// Menambahkan notifikasi baru (dipanggil oleh ReportController & AdoptionController)
  void pushNotification({
    required String targetUserId,
    required String judul,
    required String pesan,
  }) {
    final notif = AppNotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}_${_notifications.length}',
      targetUserId: targetUserId,
      judul: judul,
      pesan: pesan,
      waktu: DateTime.now(),
      isRead: false,
    );
    _notifications.insert(0, notif);
    notifyListeners();
  }

  /// Menandai satu notifikasi sebagai sudah dibaca
  void markAsRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  /// Menandai seluruh notifikasi milik pengguna sebagai sudah dibaca
  void markAllAsRead(UserModel user) {
    bool changed = false;
    for (int i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      final isForUser = n.targetUserId == user.id ||
          (user.role == UserRole.relawan && n.targetUserId == 'ALL_RELAWAN');
      if (isForUser && !n.isRead) {
        _notifications[i] = n.copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}