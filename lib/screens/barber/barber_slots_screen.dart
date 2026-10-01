import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/datetime_slot_picker.dart';
import '../../widgets/top_bar_actions.dart';

class BarberSlotsScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;

  /// Bouton retour : présent uniquement quand l'écran est ouvert par-dessus
  /// la barre d'onglets du shell.
  final VoidCallback? onBack;

  const BarberSlotsScreen({
    super.key,
    this.onNotificationTap,
    this.onBack,
  });

  @override
  State<BarberSlotsScreen> createState() => _BarberSlotsScreenState();
}

class _BarberSlotsScreenState extends State<BarberSlotsScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final slots = provider.availableSlotsForBarber(provider.currentUser!.id);
    final daySlots = slots.where((slot) => 
      slot.dateTime.year == _selectedDate.year &&
      slot.dateTime.month == _selectedDate.month &&
      slot.dateTime.day == _selectedDate.day
    ).toList();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Mes Créneaux', style: TextStyle(color: Colors.white)),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSlotDialog(context),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouveau créneau',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Sélecteur de date
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: kCardColor,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Sélectionnez un jour :',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: kPrimaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: kPrimaryColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: kPrimaryColor.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              DateFormat('EEE dd MMM', 'fr_FR')
                                  .format(_selectedDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Liste des créneaux du jour
          Expanded(
            child: daySlots.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.schedule,
                              size: 64, color: kTextMutedColor),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucun créneau pour ce jour',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: kTextSecondaryColor, fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ajoutez vos disponibilités',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: kTextMutedColor, fontSize: 14),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => _showAddSlotDialog(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text(
                              'Ajouter un créneau',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: daySlots.length,
                    itemBuilder: (context, index) {
                      final slot = daySlots[index];
                      return _SlotCard(slot: slot);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
              surface: kCardColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showAddSlotDialog(BuildContext context) {
    final provider = context.read<AppProvider>();
    final existingSlots = provider.timeSlots
        .where((slot) => slot.barberId == provider.currentUser!.id)
        .map((slot) => slot.dateTime)
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DateTimeSlotPicker(
        existingSlots: existingSlots,
        onSlotSelected: (dateTime) async {
          // L'ID est généré par le provider pour garantir l'unicité.
          final slot = TimeSlot(
            id: 'pending',
            barberId: provider.currentUser!.id,
            dateTime: dateTime,
          );

          final added = await provider.addTimeSlot(slot);
          if (!context.mounted) return;

          if (added == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ce créneau existe déjà'),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Créneau ${DateFormat('dd/MM à HH:mm').format(dateTime)} ajouté'),
              backgroundColor: kPrimaryColor,
            ),
          );

          // Mettre à jour la date sélectionnée si nécessaire
          setState(() {
            _selectedDate = DateTime(
              dateTime.year,
              dateTime.month,
              dateTime.day,
            );
          });
        },
      ),
    );
  }

}

class _SlotCard extends StatelessWidget {
  final TimeSlot slot;
  
  const _SlotCard({required this.slot});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('HH:mm');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: slot.isBooked ? Colors.red : kPrimaryColor,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: slot.isBooked 
                  ? Colors.red.withOpacity(0.2)
                  : kPrimaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              slot.isBooked ? Icons.event_busy : Icons.access_time,
              color: slot.isBooked ? Colors.red : kPrimaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fmt.format(slot.dateTime),
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  slot.isBooked ? 'Réservé' : 'Disponible',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: slot.isBooked ? Colors.red : kPrimaryColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (!slot.isBooked)
            IconButton(
              onPressed: () => _deleteSlot(context, slot),
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
        ],
      ),
    );
  }

  void _deleteSlot(BuildContext context, TimeSlot slot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('Supprimer le créneau', style: TextStyle(color: kTextPrimaryColor)),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ce créneau de ${DateFormat('HH:mm').format(slot.dateTime)} ?',
          style: const TextStyle(color: kTextSecondaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: kTextSecondaryColor)),
          ),
          TextButton(
            onPressed: () {
              context.read<AppProvider>().deleteTimeSlot(slot.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Créneau supprimé'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}