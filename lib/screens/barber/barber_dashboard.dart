import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import 'barber_appointments_screen.dart';
import 'barber_styles_screen.dart';
import 'barber_stats_screen.dart';
import 'barber_profile_screen.dart';
import 'barber_slots_screen.dart';

class BarberDashboard extends StatefulWidget {
  const BarberDashboard({super.key});
  
  @override
  State<BarberDashboard> createState() => _BarberDashboardState();
}

class _BarberDashboardState extends State<BarberDashboard> {
  int _index = 0;

  final _screens = const [
    BarberAppointmentsScreen(),
    BarberSlotsScreen(),
    BarberStylesScreen(),
    BarberStatsScreen(),
    BarberProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final stats = provider.getBarberStats();
    final pendingCount = stats['pendingAppointments'] ?? 0;

    return Scaffold(
      backgroundColor: kBgColor,
      body: _screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        backgroundColor: kPrimaryColor,
        selectedItemColor: kGoldColor,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.calendar_today),
                if (pendingCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        '$pendingCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Rendez-vous',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Créneaux',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.photo_library_outlined),
            label: 'Coiffures',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistiques',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}