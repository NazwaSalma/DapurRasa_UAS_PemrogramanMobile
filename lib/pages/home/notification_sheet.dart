import 'package:flutter/material.dart';
import '../../services/notification_service.dart';
import '../../models/notification_model.dart';

class NotificationSheet extends StatelessWidget {
  final String currentUserId;
  
  const NotificationSheet({Key? key, required this.currentUserId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Tandai semua dibaca saat panel dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().markAllAsRead(currentUserId);
    });

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.only(top: 12),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifikasi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      NotificationService().clearAll(currentUserId);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Bersihkan',
                      style: TextStyle(
                        color: Color(0xFFF28A3F),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            
            // Content
            Flexible(
              child: ValueListenableBuilder<List<AppNotification>>(
                valueListenable: NotificationService().notifications,
                builder: (context, notifs, child) {
                  if (notifs.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada notifikasi',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: notifs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF5F5F5)),
                    itemBuilder: (context, index) {
                      final notif = notifs[index];
                      return _buildNotificationTile(notif);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile(AppNotification notif) {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (notif.type) {
      case 'auth':
        iconData = Icons.login_rounded;
        iconColor = const Color(0xFF2B8905); // Hijau
        bgColor = const Color(0xFFEBF7E6);
        break;
      case 'security':
        iconData = Icons.lock_outline_rounded;
        iconColor = const Color(0xFFF28A3F); // Oranye
        bgColor = const Color(0xFFFFF0E6);
        break;
      default:
        iconData = Icons.notifications_active_outlined;
        iconColor = const Color(0xFF4A90E2); // Biru
        bgColor = const Color(0xFFEAF2F8);
    }

    // Format waktu manual (dd MMM yyyy, HH:mm)
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    final day = notif.timestamp.day.toString().padLeft(2, '0');
    final month = months[notif.timestamp.month - 1];
    final year = notif.timestamp.year.toString();
    final hour = notif.timestamp.hour.toString().padLeft(2, '0');
    final minute = notif.timestamp.minute.toString().padLeft(2, '0');
    final timeStr = '$day $month $year, $hour:$minute';

    return Container(
      color: notif.isRead ? Colors.transparent : const Color(0xFFFFFDF5),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notif.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w800,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notif.message,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          if (!notif.isRead)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: Color(0xFFF28A3F),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
