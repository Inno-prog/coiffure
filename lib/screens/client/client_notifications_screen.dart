import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

class ClientNotificationsScreen extends StatelessWidget {
  const ClientNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final notifications = provider.notifications;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Notifications', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          if (notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () {
                for (final notif in notifications.where((n) => !n.isRead)) {
                  provider.markNotificationAsRead(notif.id);
                }
              },
              child: const Text(
                'Tout marquer lu',
                style: TextStyle(color: kGoldColor, fontSize: 12),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.white38),
                  SizedBox(height: 16),
                  Text(
                    'Aucune notification',
                    style: TextStyle(color: Colors.white60, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Vous serez notifié des mises à jour de vos rendez-vous',
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationCard(notification: notification);
              },
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  
  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    final fmt = DateFormat('dd MMM yyyy à HH:mm', 'fr_FR');

    IconData icon;
    Color iconColor;

    switch (notification.type) {
      case NotificationType.appointment:
        icon = Icons.calendar_today;
        iconColor = Colors.blue;
        break;
      case NotificationType.validation:
        icon = Icons.check_circle;
        iconColor = Colors.green;
        break;
      case NotificationType.cancellation:
        icon = Icons.cancel;
        iconColor = Colors.red;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead ? kCardColor : kCardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: notification.isRead 
            ? null 
            : Border.all(color: kGoldColor.withOpacity(0.3), width: 1),
      ),
      child: ListTile(
        onTap: () {
          if (!notification.isRead) {
            provider.markNotificationAsRead(notification.id);
          }
        },
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              fmt.format(notification.createdAt),
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
        trailing: notification.isRead 
            ? null 
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kGoldColor,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}