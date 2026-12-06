import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../../core/theme/app_theme.dart';

class PageNotifikasi extends StatelessWidget {
  const PageNotifikasi({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final notifCtrl = context.watch<NotificationController>();
    final items = notifCtrl.notificationsForUser(user);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (items.any((n) => !n.isRead))
            TextButton(
              onPressed: () => notifCtrl.markAllAsRead(user),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryTeal,
              ),
              child: const Text(
                'Tandai Dibaca',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Belum ada notifikasi untuk akun Anda.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final n = items[index];
                return Card(
                  color: n.isRead ? AppColors.surface : AppColors.infoTint,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: n.isRead
                          ? AppColors.border
                          : AppColors.info.withValues(alpha: 0.3),
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: n.isRead
                          ? AppColors.background
                          : AppColors.primaryTealTint,
                      child: Icon(
                        Icons.notifications_active_outlined,
                        color: n.isRead
                            ? AppColors.textSecondary
                            : AppColors.primaryTeal,
                      ),
                    ),
                    title: Text(
                      n.judul,
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontWeight:
                            n.isRead ? FontWeight.w500 : FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          n.pesan,
                          style: const TextStyle(color: AppColors.textMain),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateFormat('dd MMM yyyy, HH:mm').format(n.waktu),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => notifCtrl.markAsRead(n.id),
                  ),
                );
              },
            ),
    );
  }
}