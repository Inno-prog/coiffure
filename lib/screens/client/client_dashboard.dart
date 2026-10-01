import '../../widgets/nav_icon.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import 'client_appointments_screen.dart';
import 'client_profile_screen.dart';
import 'client_notifications_screen.dart';
import '../home_screen.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});
  
  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  int _index = 0;

  void _goToTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final unreadCount = provider.unreadNotificationsCount;

    final screens = [
      HomeScreen(
        onNotificationTap: () => _goToTab(2),
        onNavigateTab: _goToTab,
      ),
      ClientAppointmentsScreen(
        onNotificationTap: () => _goToTab(2),
      ),
      ClientNotificationsScreen(
        onNotificationTap: () => _goToTab(2),
      ),
      ClientProfileScreen(
        onNotificationTap: () => _goToTab(2),
      ),
    ];

    return Scaffold(
      backgroundColor: kBgColor,
      body: IndexedStack(
        index: _index,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: kPrimaryColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color(0x99FFFFFF),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.home, selected: _index == 0),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.calendar_today, selected: _index == 1),
            label: 'Rendez-vous',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(
              icon: Icons.notifications,
              selected: _index == 2,
              badge: unreadCount > 0
                  ? Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        '$unreadCount',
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
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: NavIcon(icon: Icons.person, selected: _index == 3),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}