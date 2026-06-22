import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/datetime_slot_picker.dart';

class BarberSlotsScreen extends StatefulWidget {
  const BarberSlotsScreen({super.key});

  @override
  State<BarberSlotsScreen> createState() => _BarberSlotsScreenState();
}

class _BarberSlotsScreenState extends State<BarberSlotsScreen> {
  DateTime _selectedDate = DateTime.now();
  final List<TimeOfDay> _workingHours = [
    const TimeOfDay(hour: 9, minute: 0),
    const TimeOfDay(hour: 10, minute: 0),
    const TimeOfDay(hour: 11, minute: 0),
    const TimeOfDay(hour: 14, minute: 0),
    const TimeOfDay(hour: 15, minute: 0),
    const TimeOfDay(hour: 16, minute: 0),
    const TimeOfDay(hour: 17, minute: 0),
  ];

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
        actions: [
          IconButton(
            onPressed: () => _showAddSlotDialog(context),
            icon: const Icon(Icons.add, color: kGoldColor),
          ),
        ],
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sélectionnez un jour :',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: kGoldColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kGoldColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today, color: kGoldColor, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('EEE dd MMM', 'fr_FR').format(_selectedDate),
                          style: const TextStyle(color: kGoldColor, fontWeight: FontWeight.bold),
                        ),
                      ],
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.schedule, size: 64, color: Colors.white38),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucun créneau pour ce jour',
                          style: TextStyle(color: Colors.white60, fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ajoutez vos disponibilités',
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _showAddSlotDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGoldColor,
                            foregroundColor: kPrimaryColor,
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter un créneau'),
                        ),
                      ],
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
            colorScheme: const ColorScheme.dark(
              primary: kGoldColor,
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
        onSlotSelected: (dateTime) {
          final slot = TimeSlot(
            id: 'slot_${DateTime.now().millisecondsSinceEpoch}',
            barberId: provider.currentUser!.id,
            dateTime: dateTime,
          );
          
          provider.addTimeSlot(slot);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Créneau ${DateFormat('dd/MM à HH:mm').format(dateTime)} ajouté'),
              backgroundColor: Colors.green,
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
          color: slot.isBooked ? Colors.red : Colors.green,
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
                  : Colors.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              slot.isBooked ? Icons.event_busy : Icons.access_time,
              color: slot.isBooked ? Colors.red : Colors.green,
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
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  slot.isBooked ? 'Réservé' : 'Disponible',
                  style: TextStyle(
                    color: slot.isBooked ? Colors.red : Colors.green,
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
        title: const Text('Supprimer le créneau', style: TextStyle(color: Colors.white)),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ce créneau de ${DateFormat('HH:mm').format(slot.dateTime)} ?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.white60)),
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