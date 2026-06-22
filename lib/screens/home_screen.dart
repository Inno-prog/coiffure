import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'auth_screen.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppUser? _selectedBarber;
  bool _isAuthExpanded = false;

  void _goToAuth() => Navigator.push(
    context, 
    MaterialPageRoute(builder: (_) => const AuthScreen())
  );

  void _bookAppointment(HaircutStyle style) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingScreen(style: style),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final barbers = provider.barbers;
    
    if (_selectedBarber == null && barbers.isNotEmpty) {
      _selectedBarber = barbers.first;
    }

    // Afficher toutes les coiffures de tous les coiffeurs sur la page d'accueil
    final allStyles = provider.haircutStyles;
    // Afficher tous les créneaux disponibles
    final allSlots = provider.allAvailableSlots;

    return Scaffold(
      backgroundColor: kBgColor,
      body: CustomScrollView(
        slivers: [
          // AppBar avec logo et boutons dynamiques
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: kPrimaryColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Fond dégradé
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
                      ),
                    ),
                  ),
                  // Motifs décoratifs
                  Positioned(
                    right: -40, top: -40,
                    child: Container(
                      width: 200, height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kGoldColor.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -30, bottom: -30,
                    child: Container(
                      width: 150, height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kGoldColor.withOpacity(0.06),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Logo fixe dans la barre d'app
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kGoldColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.content_cut, color: kGoldColor, size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  'CoiffPro',
                  style: TextStyle(
                    color: kGoldColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0
                  )
                ),
              ],
            ),
            // Boutons connexion/inscription dynamiques
            actions: [
              if (!provider.isAuthenticated) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: _isAuthExpanded ? 140 : 100,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isAuthExpanded) ...[
                        TextButton(
                          onPressed: _goToAuth,
                          style: TextButton.styleFrom(
                            backgroundColor: kGoldColor.withOpacity(0.15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: const Size(60, 28),
                          ),
                          child: const Text('Connexion', style: TextStyle(color: kGoldColor, fontSize: 10)),
                        ),
                        const SizedBox(width: 4),
                      ],
                      GestureDetector(
                        onTap: () {
                          if (_isAuthExpanded) {
                            _goToAuth();
                          } else {
                            setState(() => _isAuthExpanded = true);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: const Border.fromBorderSide(BorderSide(color: kGoldColor, width: 1)),
                          ),
                          child: Text(
                            _isAuthExpanded ? 'Inscription' : 'Compte',
                            style: const TextStyle(color: kGoldColor, fontSize: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                IconButton(
                  onPressed: () => provider.logout(),
                  icon: const Icon(Icons.logout, color: Colors.white70),
                ),
              ],
              const SizedBox(width: 8),
            ],
          ),

          // Sélecteur coiffeur
          if (barbers.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(children: [
                  Icon(Icons.person_outline, color: kGoldColor, size: 18),
                  SizedBox(width: 6),
                  Text('Nos coiffeurs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: barbers.length,
                  itemBuilder: (_, i) {
                    final barber = barbers[i];
                    final selected = _selectedBarber?.id == barber.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBarber = barber),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        child: Column(
                          children: [
                            Container(
                              width: 54, height: 54,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: selected
                                    ? LinearGradient(colors: [kGoldColor, kGoldColor.withOpacity(0.7)])
                                    : null,
                                color: selected ? null : kCardColor,
                                border: Border.all(
                                  color: selected ? kGoldColor : Colors.white24, 
                                  width: 2
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  barber.name[0].toUpperCase(),
                                  style: TextStyle(
                                    color: selected ? Colors.white : Colors.white54,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold
                                  )
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              barber.name.split(' ').first,
                              style: TextStyle(
                                color: selected ? kGoldColor : Colors.white54,
                                fontSize: 11,
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal
                              )
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // Section coiffures - Affichage de toutes les coiffures
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(children: [
                    Icon(Icons.auto_awesome, color: kGoldColor, size: 18),
                    SizedBox(width: 6),
                    Text('Toutes nos coiffures', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  ]),
                  if (provider.isAuthenticated)
                    GestureDetector(
                      onTap: () => _goToAuth(),
                      child: const Text('Réserver →', style: TextStyle(color: kGoldColor, fontSize: 13)),
                    ),
                ],
              ),
            ),
          ),

          if (allStyles.isEmpty)
            const SliverToBoxAdapter(
              child: _EmptyState(
                icon: Icons.photo_library_outlined, 
                text: 'Aucune coiffure publiée pour le moment'
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final style = allStyles[i];
                    final barber = barbers.firstWhere(
                      (b) => b.id == style.barberId,
                      orElse: () => AppUser(
                        id: 'unknown',
                        name: 'Coiffeur inconnu',
                        email: '',
                        password: '',
                        role: UserRole.barber,
                      ),
                    );
                    
                    return _StyleCard(
                      style: style,
                      barber: barber,
                      onBook: provider.isAuthenticated 
                        ? () => _bookAppointment(style)
                        : _goToAuth,
                    );
                  },
                  childCount: allStyles.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
              ),
            ),

          // Section créneaux
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 10),
              child: Row(children: [
                Icon(Icons.schedule, color: kGoldColor, size: 18),
                SizedBox(width: 6),
                Text('Créneaux disponibles', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ]),
            ),
          ),

          if (allSlots.isEmpty)
            const SliverToBoxAdapter(
              child: _EmptyState(icon: Icons.event_busy, text: 'Aucun créneau disponible'),
            )
          else
            SliverToBoxAdapter(
              child: _SlotsSection(
                slots: allSlots, 
                barbers: barbers,
                onTap: provider.isAuthenticated ? () {} : _goToAuth
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

// Widget carte coiffure
class _StyleCard extends StatelessWidget {
  final HaircutStyle style;
  final AppUser barber;
  final VoidCallback onBook;
  
  const _StyleCard({required this.style, required this.barber, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        decoration: BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), 
              blurRadius: 8, 
              offset: const Offset(0, 3)
            )
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  StyleImage(imageUrl: style.imageUrl, isLocalPath: style.isLocalPath),
                  // Badge prix
                  Positioned(
                    bottom: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${style.price.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(color: kGoldColor, fontWeight: FontWeight.bold, fontSize: 12)
                      ),
                    ),
                  ),
                  // Badge coiffeur
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: kGoldColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person, size: 10, color: kPrimaryColor),
                          const SizedBox(width: 2),
                          Text(
                            barber.name.split(' ').first,
                            style: const TextStyle(
                              color: kPrimaryColor, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 9
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis
                  ),
                  const SizedBox(height: 2),
                  Text(
                    style.description,
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24, 
                  borderRadius: BorderRadius.circular(2)
                ),
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 220, 
                width: double.infinity,
                child: StyleImage(imageUrl: style.imageUrl, isLocalPath: style.isLocalPath),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        style.name,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person, size: 14, color: kGoldColor),
                          const SizedBox(width: 4),
                          Text(
                            'par ${barber.name}',
                            style: const TextStyle(color: kGoldColor, fontSize: 12, fontWeight: FontWeight.w500)
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: kGoldColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kGoldColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    '${style.price.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(color: kGoldColor, fontWeight: FontWeight.bold)
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(style.description, style: const TextStyle(color: Colors.white60, height: 1.5)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  onBook();
                },
                icon: const Icon(Icons.calendar_today, color: kPrimaryColor, size: 18),
                label: const Text('Réserver ce style', style: TextStyle(color: kPrimaryColor, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGoldColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Widget section créneaux
class _SlotsSection extends StatelessWidget {
  final List<TimeSlot> slots;
  final List<AppUser> barbers;
  final VoidCallback onTap;
  
  const _SlotsSection({required this.slots, required this.barbers, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE dd MMM', 'fr_FR');
    final fmtTime = DateFormat('HH:mm');

    final Map<String, List<TimeSlot>> grouped = {};
    for (final slot in slots.take(3)) {
      grouped.putIfAbsent(fmt.format(slot.dateTime), () => []).add(slot);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: grouped.entries.map((entry) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kCardColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kGoldColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.key,
                      style: const TextStyle(color: kGoldColor, fontWeight: FontWeight.bold, fontSize: 12)
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entry.value.length} créneau${entry.value.length > 1 ? 'x' : ''}',
                    style: const TextStyle(color: Colors.white38, fontSize: 11)
                  ),
                ]),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.value.take(3).map((slot) {
                    final barber = barbers.firstWhere(
                      (b) => b.id == slot.barberId,
                      orElse: () => AppUser(
                        id: 'unknown',
                        name: 'Coiffeur inconnu',
                        email: '',
                        password: '',
                        role: UserRole.barber,
                      ),
                    );
                    
                    return GestureDetector(
                      onTap: onTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade700),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min, 
                              children: [
                                const Icon(Icons.access_time, size: 13, color: Colors.green),
                                const SizedBox(width: 5),
                                Text(
                                  fmtTime.format(slot.dateTime),
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)
                                ),
                              ]
                            ),
                            const SizedBox(height: 2),
                            Text(
                              barber.name.split(' ').first,
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Widget état vide
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: Colors.white12),
            const SizedBox(height: 10),
            Text(
              text, 
              style: const TextStyle(color: Colors.white24, fontSize: 13),
              textAlign: TextAlign.center
            ),
          ],
        ),
      ),
    );
  }
}