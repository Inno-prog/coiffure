import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/quick_actions.dart';
import '../../widgets/top_bar_actions.dart';

/// Onglet « Accueil » du coiffeur : synthèse de l'activité et actions rapides
/// vers les rendez-vous, les créneaux, les coiffures et les statistiques.
class BarberHomeScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;

  /// Permet aux actions rapides de rester dans le shell et de changer d'onglet.
  final void Function(int index)? onNavigateTab;

  /// Ouvre les statistiques sans quitter le shell (donc sans perdre la barre
  /// d'onglets du bas).
  final VoidCallback? onOpenStats;

  /// Ouvre le profil du coiffeur.
  final VoidCallback? onOpenProfile;

  /// Ouvre les créneaux (n'est plus un onglet, accessible via action rapide).
  final VoidCallback? onOpenSlots;

  const BarberHomeScreen({
    super.key,
    this.onNotificationTap,
    this.onNavigateTab,
    this.onOpenStats,
    this.onOpenProfile,
    this.onOpenSlots,
  });

  @override
  State<BarberHomeScreen> createState() => _BarberHomeScreenState();
}

class _BarberHomeScreenState extends State<BarberHomeScreen> {
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final provider = context.read<AppProvider>();
    final stats = await provider.getBarberStats();
    if (mounted) setState(() => _stats = stats);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final appointments = provider.getBarberAppointments();
    final pending = appointments
        .where((a) => a.status == AppointmentStatus.pending)
        .toList();
    final today = appointments
        .where((a) =>
            a.status == AppointmentStatus.accepted &&
            a.dateTime.year == DateTime.now().year &&
            a.dateTime.month == DateTime.now().month &&
            a.dateTime.day == DateTime.now().day)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final user = provider.currentUser;
    final styleCount = user == null ? 0 : provider.stylesForBarber(user.id).length;
    final slotCount = provider.timeSlots
        .where((s) => user != null && s.barberId == user.id)
        .length;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        surfaceTintColor: Colors.transparent,
        title: const Text('Accueil', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          TopBarActions(onNotificationTap: widget.onNotificationTap),
        ],
      ),
      body: RefreshIndicator(
        color: kPrimaryColor,
        backgroundColor: kPrimaryColor,
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _GreetingCard(
              name: user?.name ?? '',
              pendingCount: pending.length,
              todayCount: today.length,
            ),
            const SizedBox(height: 22),

            // Synthèse chiffrée
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'Rendez-vous',
                    value: appointments.length,
                    icon: Icons.event_note_rounded,
                    onTap: () => widget.onNavigateTab?.call(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    label: 'Coiffures',
                    value: styleCount,
                    icon: Icons.content_cut_rounded,
                    onTap: () => widget.onNavigateTab?.call(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    label: 'Créneaux',
                    value: slotCount,
                    icon: Icons.schedule_rounded,
                    onTap: () => widget.onOpenSlots?.call(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Actions rapides
            QuickActions(
              title: 'Actions rapides',
              actions: [
                QuickAction(
                  label: 'Créneaux',
                  icon: Icons.schedule_rounded,
                  onTap: () => widget.onOpenSlots?.call(),
                  badge: '$slotCount publiés',
                ),
                QuickAction(
                  label: 'Coiffures',
                  icon: Icons.content_cut_rounded,
                  onTap: () => widget.onNavigateTab?.call(2),
                  badge: '$styleCount publiées',
                ),
                QuickAction(
                  label: 'Statistiques',
                  icon: Icons.insights_rounded,
                  onTap: () => widget.onOpenStats?.call(),
                  badge: 'Gains et activité',
                ),
                QuickAction(
                  label: 'Mon profil',
                  icon: Icons.person_rounded,
                  onTap: () => widget.onOpenProfile?.call(),
                  badge: 'Modifier mes infos',
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Prochains rendez-vous
            _SectionTitle(
              icon: Icons.upcoming_rounded,
              title: 'Prochains rendez-vous',
            ),
            const SizedBox(height: 12),
            if (today.isEmpty)
              _EmptyToday(onRefresh: _loadStats)
            else
              ...today.take(3).map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _UpcomingTile(appointment: a),
                    ),
                  ),
            const SizedBox(height: 12),

            // Gains du mois
            _SectionTitle(
              icon: Icons.savings_rounded,
              title: 'Gains du mois',
            ),
            const SizedBox(height: 12),
            _EarningsTile(
              earnings: (_stats['monthlyEarnings'] as num?)?.toDouble() ?? 0.0,
              count: (_stats['monthlyAppointments'] as num?)?.toInt() ?? 0,
            ),
          ],
        ),
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final String name;
  final int pendingCount;
  final int todayCount;

  const _GreetingCard({
    required this.name,
    required this.pendingCount,
    required this.todayCount,
  });


  @override
  Widget build(BuildContext context) {
    final firstName = name.isNotEmpty ? name.split(' ').first : '';
    final greeting = firstName.isEmpty ? 'Bienvenue' : 'Bienvenue $firstName';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryColor, kPrimaryColor],
        ),
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Text(
              firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
              style: const TextStyle(
                color: kPrimaryColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pendingCount > 0
                      ? '$pendingCount demande(s) en attente'
                      : 'Aucune demande en attente',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                if (todayCount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '$todayCount rendez-vous aujourd\'hui',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final VoidCallback? onTap;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        splashColor: kPrimaryColor.withValues(alpha: 0.12),
        highlightColor: kPrimaryColor.withValues(alpha: 0.06),
        child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorderColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: kPrimaryColor, size: 20),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(
                color: kTextPrimaryColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextSecondaryColor, fontSize: 11),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: kPrimaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            color: kTextPrimaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  final Appointment appointment;

  const _UpcomingTile({required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              DateFormat('HH:mm', 'fr_FR').format(appointment.dateTime),
              style: const TextStyle(
                color: kPrimaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  appointment.styleName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${appointment.price.toStringAsFixed(0)} FCFA',
            style: const TextStyle(
              color: kPrimaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsTile extends StatelessWidget {
  final double earnings;
  final int count;

  const _EarningsTile({required this.earnings, required this.count});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.decimalPattern('fr_FR');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.savings_rounded,
                color: kPrimaryColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: earnings),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${currency.format(value.round())} FCFA',
                      style: const TextStyle(
                        color: kTextPrimaryColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count rendez-vous accepté(s)',
                  style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyToday({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kBorderColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.free_breakfast_rounded,
                size: 28, color: kTextMutedColor),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aucun rendez-vous aujourd\'hui',
            style: TextStyle(color: kTextSecondaryColor, fontSize: 15),
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Actualiser'),
            style: FilledButton.styleFrom(
              foregroundColor: kPrimaryColor,
              backgroundColor: kPrimaryColor.withValues(alpha: 0.16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}