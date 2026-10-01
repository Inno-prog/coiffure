import '../../widgets/nav_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import 'barber_appointments_screen.dart';
import 'barber_home_screen.dart';
import 'barber_styles_screen.dart';
import 'barber_stats_screen.dart';
import 'barber_profile_screen.dart';
import 'barber_slots_screen.dart';
import '../client/client_notifications_screen.dart';

/// Pages affichées dans le corps du shell, par-dessus les onglets, sans
/// perdre la barre d'onglets du bas.
enum _Overlay { none, notifications, slots, stats }

class BarberDashboard extends StatefulWidget {
  const BarberDashboard({super.key});

  @override
  State<BarberDashboard> createState() => _BarberDashboardState();
}

class _BarberDashboardState extends State<BarberDashboard> {
  int _index = 0;
  int _pendingCount = 0;
  _Overlay _overlay = _Overlay.none;

  /// Accueil, Rendez-vous, Coiffures, Profil.
  /// Les créneaux et les statistiques sont accessibles depuis les actions
  /// rapides de l'onglet Accueil.
  List<Widget> get _tabScreens => [
    BarberHomeScreen(
      onNotificationTap: _showNotifications,
      onNavigateTab: _goToTab,
      onOpenSlots: () => _setOverlay(_Overlay.slots),
      onOpenStats: () => _setOverlay(_Overlay.stats),
      onOpenProfile: () => _goToTab(3),
    ),
    BarberAppointmentsScreen(onNotificationTap: _showNotifications),
    BarberStylesScreen(onNotificationTap: _showNotifications),
    BarberProfileScreen(onNotificationTap: _showNotifications),
  ];

  void _goToTab(int index) => setState(() {
    _index = index;
    _overlay = _Overlay.none;
  });

  void _setOverlay(_Overlay overlay) => setState(() => _overlay = overlay);

  void _showNotifications() => _setOverlay(_Overlay.notifications);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadPendingCount();
  }

  Future<void> _loadPendingCount() async {
    final provider = context.read<AppProvider>();
    final stats = await provider.getBarberStats();
    if (mounted) {
      setState(() {
        _pendingCount = (stats['pendingAppointments'] as num?)?.toInt() ?? 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _pendingCount;

    return Scaffold(
      backgroundColor: kBgColor,
      body: Stack(
        children: [
          _tabScreens[_index],
          if (_overlay != _Overlay.none)
            Positioned.fill(child: _buildOverlay()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _goToTab,
        backgroundColor: kPrimaryColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color(0x99FFFFFF),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: NavIcon(
              icon: Icons.home_rounded,
              selected: _index == 0,
              badge: pendingCount > 0
                  ? Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 15,
                        minHeight: 15,
                      ),
                      child: Text(
                        '$pendingCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : null,
            ),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.event_note_rounded, selected: _index == 1),
            label: 'Rendez-vous',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.content_cut, selected: _index == 2),
            label: 'Coiffures',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.person, selected: _index == 3),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    switch (_overlay) {
      case _Overlay.notifications:
        return ClientNotificationsScreen(
          onNotificationTap: _hideOverlay,
          onClose: _hideOverlay,
        );
      case _Overlay.slots:
        return BarberSlotsScreen(
          onNotificationTap: _showNotifications,
          onBack: _hideOverlay,
        );
      case _Overlay.stats:
        return BarberStatsScreen(
          onNotificationTap: _showNotifications,
          onBack: _hideOverlay,
        );
      case _Overlay.none:
        return const SizedBox.shrink();
    }
  }

  void _hideOverlay() => setState(() => _overlay = _Overlay.none);
}