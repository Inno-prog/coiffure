import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/top_bar_actions.dart';

class ClientAppointmentsScreen extends StatelessWidget {
  final VoidCallback? onNotificationTap;

  const ClientAppointmentsScreen({
    super.key,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final appointments = provider.getClientAppointments();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Mes Rendez-vous', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          TopBarActions(
            onNotificationTap: onNotificationTap,
          ),
        ],
      ),
      body: appointments.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 64, color: kTextMutedColor),
                  SizedBox(height: 16),
                  Text(
                    'Aucun rendez-vous',
                    style: TextStyle(color: kTextSecondaryColor, fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Réservez votre première coiffure',
                    style: TextStyle(color: kTextMutedColor, fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                return _AppointmentCard(appointment: appointment);
              },
            ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  
  const _AppointmentCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    final fmt = DateFormat('EEEE dd MMMM yyyy', 'fr_FR');
    final fmtTime = DateFormat('HH:mm');

    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (appointment.status) {
      case AppointmentStatus.pending:
        statusColor = Colors.orange;
        statusText = 'En attente';
        statusIcon = Icons.access_time;
        break;
      case AppointmentStatus.accepted:
        statusColor = kPrimaryColor;
        statusText = 'Confirmé';
        statusIcon = Icons.check_circle;
        break;
      case AppointmentStatus.rejected:
        statusColor = Colors.red;
        statusText = 'Refusé';
        statusIcon = Icons.cancel;
        break;
      case AppointmentStatus.cancelled:
        statusColor = kTextMutedColor;
        statusText = 'Annulé';
        statusIcon = Icons.cancel_outlined;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kShadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec statut
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  appointment.styleName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 16),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Informations du coiffeur
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    appointment.barberName[0].toUpperCase(),
                    style: const TextStyle(
                      color: kPrimaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.barberName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kTextPrimaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Coiffeur professionnel',
                      style: TextStyle(
                        color: kTextSecondaryColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Date et heure
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: kPrimaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    fmt.format(appointment.dateTime),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kTextPrimaryColor, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.access_time, color: kPrimaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  fmtTime.format(appointment.dateTime),
                  style: const TextStyle(
                    color: kPrimaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Prix et actions
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${appointment.price.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Paiement en espèces : aucun règlement en ligne.
              // Le coiffeur marque le rendez-vous comme payé après la prestation.
              if (appointment.status == AppointmentStatus.accepted)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: (appointment.isPaid ? kPrimaryColor : kPrimaryColor)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: appointment.isPaid ? kPrimaryColor : kPrimaryColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          appointment.isPaid
                              ? Icons.check_circle_outline
                              : Icons.payments_outlined,
                          size: 16,
                          color: appointment.isPaid ? kPrimaryColor : kPrimaryColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            appointment.isPaid ? 'Payé' : 'Espèces',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  appointment.isPaid ? kPrimaryColor : kPrimaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bouton d'annulation (seulement si en attente)
              if (appointment.status == AppointmentStatus.pending)
                Flexible(
                  child: TextButton.icon(
                    onPressed: () =>
                        _showCancelDialog(context, appointment, provider),
                    icon: const Icon(Icons.cancel_outlined,
                        color: Colors.red, size: 18),
                    label: const Text(
                      'Annuler',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, Appointment appointment, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('Annuler le rendez-vous', style: TextStyle(color: kTextPrimaryColor)),
        content: const Text(
          'Êtes-vous sûr de vouloir annuler ce rendez-vous ?',
          style: TextStyle(color: kTextSecondaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non', style: TextStyle(color: kTextSecondaryColor)),
          ),
          TextButton(
            onPressed: () {
              provider.cancelAppointment(appointment.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rendez-vous annulé'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Oui, annuler', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}