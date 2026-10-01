import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'logout_button.dart';

/// Barre d'actions supérieure partagée : 2 icônes.
/// 1. Cloche de notification (avec badge de non-lus)
/// 2. Déconnexion (avec dialogue de confirmation)
///
/// L'icône profil n'est plus affichée ici car elle existe déjà dans la barre
/// d'onglets du bas.
class TopBarActions extends StatelessWidget {
  final VoidCallback? onNotificationTap;

  const TopBarActions({
    super.key,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final unreadCount = provider.unreadNotificationsCount;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Cloche de notification (juste à côté de la déconnexion)
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              tooltip: 'Notifications',
              visualDensity: VisualDensity.compact,
              onPressed: () => onNotificationTap?.call(),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: kPrimaryColor, width: 1.5),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),

        // 2. Bouton de déconnexion
        LogoutButton(onPressed: () => _confirmLogout(context, provider)),
        const SizedBox(width: 8),
      ],
    );
  }

  void _confirmLogout(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: kPrimaryColor),
            SizedBox(width: 10),
            Text(
              'Déconnexion',
              style: TextStyle(
                color: kTextPrimaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter ?',
          style: TextStyle(color: kTextSecondaryColor, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: kTextSecondaryColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              provider.logout();
            },
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}