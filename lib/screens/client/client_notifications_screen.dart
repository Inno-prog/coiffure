import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/top_bar_actions.dart';

class ClientNotificationsScreen extends StatelessWidget {
  final VoidCallback? onNotificationTap;

  /// Bouton retour : présent uniquement quand l'écran est ouvert par-dessus
  /// la barre d'onglets du shell.
  final VoidCallback? onBack;

  /// Alias de [onBack] utilisé par l'écran de notifications.
  final VoidCallback? onClose;

  const ClientNotificationsScreen({
    super.key,
    this.onNotificationTap,
    this.onBack,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final notifications = provider.notifications;
    final hasUnread = notifications.any((n) => !n.isRead);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Notifications', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        leading: onBack == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBack,
              ),
        actions: [
          TopBarActions(
            onNotificationTap: onNotificationTap,
          ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.notifications_none,
                        size: 64, color: kTextMutedColor),
                    SizedBox(height: 16),
                    Text(
                      'Aucune notification',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kTextSecondaryColor, fontSize: 18),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Vous serez notifié des mises à jour de vos rendez-vous',
                      style: TextStyle(color: kTextMutedColor, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (hasUnread)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        for (final notif in notifications.where((n) => !n.isRead)) {
                          provider.markNotificationAsRead(notif.id);
                        }
                      },
                      icon: const Icon(Icons.done_all, color: kPrimaryColor, size: 18),
                      label: const Text(
                        'Tout marquer comme lu',
                        style: TextStyle(color: kPrimaryColor, fontSize: 13),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return _NotificationCard(notification: notification);
                    },
                  ),
                ),
              ],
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
        iconColor = kPrimaryColor;
        break;
      case NotificationType.validation:
        icon = Icons.check_circle;
        iconColor = kPrimaryColor;
        break;
      case NotificationType.cancellation:
        icon = Icons.cancel;
        iconColor = Colors.red;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead ? kCardColor : kCardColor,
        borderRadius: BorderRadius.circular(12),
        border: notification.isRead 
            ? null 
            : Border.all(color: kPrimaryColor.withOpacity(0.3), width: 1),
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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: kTextPrimaryColor,
            fontSize: 16,
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message,
              style: const TextStyle(color: kTextSecondaryColor, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              fmt.format(notification.createdAt),
              style: const TextStyle(color: kTextMutedColor, fontSize: 12),
            ),
          ],
        ),
        trailing: notification.isRead 
            ? null 
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kPrimaryColor,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}