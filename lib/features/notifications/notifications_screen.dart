// lib/features/notifications/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/widgets/glass_card.dart';
import '../../theme/colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'AI Training Complete',
      message: 'Your neural network model has finished training with 94.2% accuracy',
      type: NotificationType.success,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isRead: false,
      action: 'view_model',
    ),
    NotificationItem(
      id: '2',
      title: 'New Message',
      message: 'You have a new message from the AI assistant',
      type: NotificationType.info,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: true,
      action: 'open_chat',
    ),
    NotificationItem(
      id: '3',
      title: 'System Update',
      message: 'New AI models available for deployment',
      type: NotificationType.warning,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      action: 'view_updates',
    ),
    NotificationItem(
      id: '4',
      title: 'API Limit Warning',
      message: 'You have used 80% of your monthly API quota',
      type: NotificationType.warning,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
      action: 'upgrade_plan',
    ),
    NotificationItem(
      id: '5',
      title: 'Project Completed',
      message: 'Your AI chatbot project has been successfully deployed',
      type: NotificationType.success,
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
      action: 'view_project',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Notifications', style: GoogleFonts.poppins()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.setting_2),
            onPressed: _showNotificationSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _markAllAsRead,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Mark All Read', style: GoogleFonts.inter()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearAll,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accentRed,
                      side: BorderSide(color: AppColors.accentRed.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Clear All', style: GoogleFonts.inter()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Notifications List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return _buildNotificationItem(notification);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationItem notification) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.accentRed.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Iconsax.trash, color: AppColors.accentRed),
      ),
      onDismissed: (_) => _deleteNotification(notification.id),
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Notification Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getNotificationColor(notification.type).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _getNotificationColor(notification.type).withOpacity(0.3),
                ),
              ),
              child: Icon(
                _getNotificationIcon(notification.type),
                color: _getNotificationColor(notification.type),
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            // Notification Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: GoogleFonts.inter(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeago.format(notification.timestamp),
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary.withOpacity(0.7),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Action Button
            IconButton(
              icon: const Icon(Iconsax.arrow_right_3, size: 16),
              onPressed: () => _handleNotificationAction(notification),
            ),
          ],
        ),
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return AppColors.accentGreen;
      case NotificationType.warning:
        return AppColors.accentYellow;
      case NotificationType.error:
        return AppColors.accentRed;
      case NotificationType.info:
        return AppColors.primaryBlue;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return Iconsax.tick_circle;
      case NotificationType.warning:
        return Iconsax.info_circle;
      case NotificationType.error:
        return Iconsax.close_circle;
      case NotificationType.info:
        return Iconsax.notification;
    }
  }

  void _handleNotificationAction(NotificationItem notification) {
    // Mark as read
    setState(() {
      notification.isRead = true;
    });

    // Handle different actions
    switch (notification.action) {
      case 'view_model':
        // Navigate to model screen
        break;
      case 'open_chat':
        // Navigate to chat
        break;
      case 'view_updates':
        // Navigate to updates
        break;
      case 'upgrade_plan':
        // Navigate to subscription
        break;
      case 'view_project':
        // Navigate to project
        break;
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification.isRead = true;
      }
    });
  }

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((notification) => notification.id == id);
    });
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear All Notifications?', style: GoogleFonts.poppins()),
        content: Text(
          'This will remove all your notifications. This action cannot be undone.',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _notifications.clear();
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentRed,
              foregroundColor: Colors.white,
            ),
            child: Text('Clear All', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings() {
    // Implement notification settings
  }
}

enum NotificationType { success, warning, error, info }

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;
  final String action;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
    required this.action,
  });
}