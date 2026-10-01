import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/logout_button.dart';
import '../../widgets/top_bar_actions.dart';

class BarberStatsScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;

  /// Bouton retour : présent uniquement quand l'écran est ouvert par-dessus
  /// la barre d'onglets du shell.
  final VoidCallback? onBack;

  /// Alias de [onBack] utilisé par l'écran de notifications.
  final VoidCallback? onClose;

  const BarberStatsScreen({
    super.key,
    this.onNotificationTap,
    this.onBack,
    this.onClose,
  });

  @override
  State<BarberStatsScreen> createState() => _BarberStatsScreenState();
}

class _BarberStatsScreenState extends State<BarberStatsScreen> {
  Map<String, dynamic> _stats = {};
  List<Appointment> _appointments = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final provider = context.read<AppProvider>();
    final stats = await provider.getBarberStats();
    final appointments = provider.getBarberAppointments();
    if (mounted) {
      setState(() {
        _stats = stats;
        _appointments = appointments;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    final appointments = _appointments;
    final provider = context.watch<AppProvider>();

    final totalAppointments = (stats['totalAppointments'] as num?)?.toInt() ?? 0;
    final monthlyAppointments = (stats['monthlyAppointments'] as num?)?.toInt() ?? 0;
    final monthlyEarnings = (stats['monthlyEarnings'] as num?)?.toDouble() ?? 0.0;
    final pendingAppointments =
        (stats['pendingAppointments'] as num?)?.toInt() ?? 0;

    final acceptedAppointments = appointments
        .where((a) => a.status == AppointmentStatus.accepted)
        .length;
    final rejectedAppointments = appointments
        .where((a) => a.status == AppointmentStatus.rejected)
        .length;

    final monthlySeries = _buildMonthlySeries(appointments);
    final acceptanceRate = appointments.isEmpty
        ? 0.0
        : acceptedAppointments / appointments.length;

    final currency = NumberFormat.decimalPattern('fr_FR');

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        surfaceTintColor: Colors.transparent,
        title: const Text('Statistiques', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        leading: widget.onBack == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: widget.onBack,
              ),
        actions: [
          TopBarActions(
            onNotificationTap: widget.onNotificationTap,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: kAccentColor,
        backgroundColor: kPrimaryColor,
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _Reveal(
              child: _EarningsHeroCard(
                earnings: monthlyEarnings,
                appointmentCount: monthlyAppointments,
                currency: currency,
              ),
            ),
            const SizedBox(height: 24),
            _Reveal(
              delay: const Duration(milliseconds: 80),
              child: _SectionHeader(
                icon: Icons.insights_rounded,
                title: "Vue d'ensemble",
                subtitle: acceptanceRate == 0
                    ? 'Aucune donnée pour le moment'
                    : 'Taux de réussite ${(acceptanceRate * 100).toStringAsFixed(0)} %',
              ),
            ),
            const SizedBox(height: 14),
            _Reveal(
              delay: const Duration(milliseconds: 140),
              child: _KpiGrid(
                items: [
                  _Kpi(
                    label: 'Total',
                    value: totalAppointments,
                    icon: Icons.event_available_rounded,
                    color: kPrimaryColor,
                  ),
                  _Kpi(
                    label: 'En attente',
                    value: pendingAppointments,
                    icon: Icons.hourglass_top_rounded,
                    color: const Color(0xFFFFB74D),
                  ),
                  _Kpi(
                    label: 'Acceptés',
                    value: acceptedAppointments,
                    icon: Icons.check_circle_rounded,
                    color: kPrimaryColor,
                  ),
                  _Kpi(
                    label: 'Refusés',
                    value: rejectedAppointments,
                    icon: Icons.cancel_rounded,
                    color: const Color(0xFFE57373),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Reveal(
              delay: const Duration(milliseconds: 200),
              child: _SectionHeader(
                icon: Icons.show_chart_rounded,
                title: 'Évolution des gains',
                subtitle: '6 derniers mois',
              ),
            ),
            const SizedBox(height: 14),
            _Reveal(
              delay: const Duration(milliseconds: 260),
              child: _BarChartCard(
                series: monthlySeries,
                currency: currency,
              ),
            ),
            const SizedBox(height: 24),
            _Reveal(
              delay: const Duration(milliseconds: 440),
              child: _SectionHeader(
                icon: Icons.history_rounded,
                title: 'Activité récente',
                subtitle: '5 derniers rendez-vous',
              ),
            ),
            const SizedBox(height: 14),
            if (appointments.isEmpty)
              _Reveal(
                delay: const Duration(milliseconds: 500),
                child: _EmptyState(onRetry: _loadStats),
              )
            else
              ...List.generate(appointments.take(5).length, (i) {
                return _Reveal(
                  delay: Duration(milliseconds: 480 + i * 70),
                  child: _AppointmentTile(appointment: appointments[i]),
                );
              }),
            const SizedBox(height: 8),
            _Reveal(
              delay: const Duration(milliseconds: 620),
              child: _ProfileCard(
                name: provider.currentUser?.name ?? '',
                createdAt:
                    provider.currentUser?.createdAt ?? DateTime.now(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gains des 6 derniers mois, du plus ancien au plus récent.
  List<_MonthPoint> _buildMonthlySeries(List<Appointment> appointments) {
    final now = DateTime.now();
    final points = <_MonthPoint>[];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final matching = appointments.where((a) =>
          a.dateTime.year == month.year &&
          a.dateTime.month == month.month &&
          a.status == AppointmentStatus.accepted);

      points.add(
        _MonthPoint(
          label: DateFormat('MMM', 'fr_FR').format(month),
          earnings: matching.fold<double>(0, (sum, a) => sum + a.price),
          count: matching.length,
        ),
      );
    }

    return points;
  }
}

/// Révélation progressive : fondu + translation, avec un léger retard.
class _Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const _Reveal({required this.child, this.delay = Duration.zero});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kAccentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: kPrimaryColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: kTextPrimaryColor,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: kTextSecondaryColor, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EarningsHeroCard extends StatelessWidget {
  final double earnings;
  final int appointmentCount;
  final NumberFormat currency;

  const _EarningsHeroCard({
    required this.earnings,
    required this.appointmentCount,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryColor, kPrimaryColor],
        ),
        border: Border.all(color: kAccentColor.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: kAccentColor.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _AnimatedIconBackground(
                icon: Icons.savings_rounded,
                color: kAccentColor,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gains ce mois',
                      style: TextStyle(
                        color: kTextPrimaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Rendez-vous acceptés et encaissés',
                      style: TextStyle(color: kTextSecondaryColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: earnings),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${currency.format(value.round())} FCFA',
                style: const TextStyle(
                  color: kPrimaryColor,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 14, color: kTextSecondaryColor),
              const SizedBox(width: 6),
              Text(
                '$appointmentCount rendez-vous',
                style: const TextStyle(color: kTextSecondaryColor, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedIconBackground extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AnimatedIconBackground({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _Kpi {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _Kpi({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _KpiGrid extends StatelessWidget {
  final List<_Kpi> items;

  const _KpiGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final columns = width >= 600 ? 4 : 2;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: columns == 4 ? 1.25 : 1.5,
      children: items.map((kpi) => _KpiCard(kpi: kpi)).toList(),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final _Kpi kpi;

  const _KpiCard({required this.kpi});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {},
        splashColor: kpi.color.withValues(alpha: 0.12),
        highlightColor: kpi.color.withValues(alpha: 0.06),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kpi.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(kpi.icon, color: kpi.color, size: 18),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: kpi.value.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Text(
                  value.round().toString(),
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
              Text(
                kpi.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthPoint {
  final String label;
  final double earnings;
  final int count;

  const _MonthPoint({
    required this.label,
    required this.earnings,
    required this.count,
  });
}

class _BarChartCard extends StatelessWidget {
  final List<_MonthPoint> series;
  final NumberFormat currency;

  const _BarChartCard({required this.series, required this.currency});

  @override
  Widget build(BuildContext context) {
    final maxEarnings = series.fold<double>(
      0,
      (max, p) => p.earnings > max ? p.earnings : max,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (maxEarnings <= 0)
            const SizedBox(
              height: 140,
              child: Center(
                child: Text(
                  'Pas encore de gains enregistrés',
                  style: TextStyle(color: kTextMutedColor, fontSize: 13),
                ),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: series.map((point) {
                  final ratio = point.earnings / maxEarnings;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            point.earnings > 0
                                ? currency.format(point.earnings.round())
                                : '',
                            style: const TextStyle(
                              color: kTextMutedColor,
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: ratio),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => Container(
                              height: (110 * value).clamp(4.0, 110.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: point.earnings == maxEarnings
                                      ? [kAccentColor, kAccentAltColor]
                                      : [
                                          kAccentColor.withValues(alpha: 0.45),
                                          kAccentColor.withValues(alpha: 0.85),
                                        ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            point.label,
                            style: TextStyle(
                              color: point.earnings == maxEarnings
                                  ? kPrimaryColor
                                  : kTextMutedColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  final Appointment appointment;

  const _AppointmentTile({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final dayFormat = DateFormat('dd MMM', 'fr_FR');
    final timeFormat = DateFormat('HH:mm');

    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (appointment.status) {
      case AppointmentStatus.pending:
        statusColor = const Color(0xFFFFB74D);
        statusIcon = Icons.hourglass_top_rounded;
        statusLabel = 'En attente';
        break;
      case AppointmentStatus.accepted:
        statusColor = kPrimaryColor;
        statusIcon = Icons.check_circle_rounded;
        statusLabel = 'Accepté';
        break;
      case AppointmentStatus.rejected:
        statusColor = const Color(0xFFE57373);
        statusIcon = Icons.cancel_rounded;
        statusLabel = 'Refusé';
        break;
      case AppointmentStatus.cancelled:
        statusColor = kTextMutedColor;
        statusIcon = Icons.cancel_outlined;
        statusLabel = 'Annulé';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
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
                        style: const TextStyle(
                          color: kTextSecondaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      dayFormat.format(appointment.dateTime),
                      style: const TextStyle(
                        color: kTextSecondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      timeFormat.format(appointment.dateTime),
                      style: const TextStyle(
                        color: kTextMutedColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kBorderColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_busy_rounded,
              size: 32,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun rendez-vous pour le moment',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextSecondaryColor, fontSize: 16),
          ),
          const SizedBox(height: 6),
          const Text(
            'Vos clients pourront réserver dès que vos créneaux seront publiés.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextMutedColor, fontSize: 13),
          ),
          const SizedBox(height: 18),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Actualiser'),
            style: FilledButton.styleFrom(
              foregroundColor: kPrimaryColor,
              backgroundColor: kAccentColor.withValues(alpha: 0.14),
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

class _ProfileCard extends StatelessWidget {
  final String name;
  final DateTime createdAt;

  const _ProfileCard({required this.name, required this.createdAt});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kAccentColor.withValues(alpha: 0.18),
            kAccentColor.withValues(alpha: 0.04),
          ],
        ),
        border: Border.all(color: kAccentColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kCardColor,
              border: Border.all(color: kAccentColor, width: 3),
            ),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: kAccentColor,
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
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Coiffeur professionnel',
                  style: TextStyle(color: kPrimaryColor, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Membre depuis ${DateFormat('MMMM yyyy', 'fr_FR').format(createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kTextMutedColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}