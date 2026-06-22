import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';

class TimeSlotPicker extends StatefulWidget {
  final Function(DateTime) onSlotSelected;
  final List<DateTime> existingSlots;
  
  const TimeSlotPicker({
    super.key,
    required this.onSlotSelected,
    required this.existingSlots,
  });

  @override
  State<TimeSlotPicker> createState() => _TimeSlotPickerState();
}

class _TimeSlotPickerState extends State<TimeSlotPicker> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  
  final List<TimeOfDay> _availableTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 9, minute: 0),
    const TimeOfDay(hour: 10, minute: 0),
    const TimeOfDay(hour: 11, minute: 0),
    const TimeOfDay(hour: 14, minute: 0),
    const TimeOfDay(hour: 15, minute: 0),
    const TimeOfDay(hour: 16, minute: 0),
    const TimeOfDay(hour: 17, minute: 0),
    const TimeOfDay(hour: 18, minute: 0),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          const Text(
            'Créer un créneau',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Sélecteur de date
          Card(
            color: kPrimaryColor.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: kGoldColor, width: 1),
            ),
            child: ListTile(
              leading: const Icon(Icons.calendar_today, color: kGoldColor),
              title: const Text(
                'Date',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              subtitle: Text(
                DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(_selectedDate),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
              onTap: () => _selectDate(context),
            ),
          ),
          const SizedBox(height: 16),
          
          // Sélecteur d'heure (affiché après sélection de date)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _selectedDate != DateTime.now().subtract(const Duration(days: 1)) ? null : 0,
            child: _selectedDate != DateTime.now().subtract(const Duration(days: 1))
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Heures disponibles',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2.5,
                        ),
                        itemCount: _availableTimes.length,
                        itemBuilder: (context, index) {
                          final time = _availableTimes[index];
                          final dateTime = DateTime(
                            _selectedDate.year,
                            _selectedDate.month,
                            _selectedDate.day,
                            time.hour,
                            time.minute,
                          );
                          
                          final isAlreadyBooked = widget.existingSlots.any((slot) =>
                            slot.year == dateTime.year &&
                            slot.month == dateTime.month &&
                            slot.day == dateTime.day &&
                            slot.hour == dateTime.hour &&
                            slot.minute == dateTime.minute
                          );
                          
                          final isSelected = _selectedTime == time;
                          
                          return GestureDetector(
                            onTap: isAlreadyBooked ? null : () => _selectTime(time),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isAlreadyBooked
                                    ? Colors.grey.withOpacity(0.3)
                                    : isSelected
                                        ? kGoldColor
                                        : kGoldColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isAlreadyBooked
                                      ? Colors.grey
                                      : isSelected
                                          ? kGoldColor
                                          : kGoldColor.withOpacity(0.5),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    color: isAlreadyBooked
                                        ? Colors.grey
                                        : isSelected
                                            ? kPrimaryColor
                                            : kGoldColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      
                      if (_selectedTime != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: kGoldColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: kGoldColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.schedule, color: kGoldColor),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Créneau sélectionné :',
                                    style: TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                  Text(
                                    '${DateFormat('EEE dd MMM yyyy', 'fr_FR').format(_selectedDate)} à ${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: kGoldColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          
          if (_selectedTime != null) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white38),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _confirmSlot,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGoldColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Confirmer',
                      style: TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          
          const SizedBox(height: 16),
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
      locale: const Locale('fr', 'FR'),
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
      setState(() {
        _selectedDate = picked;
        _selectedTime = null; // Reset time selection when date changes
      });
    }
  }

  void _selectTime(TimeOfDay time) {
    setState(() {
      _selectedTime = time;
    });
  }

  void _confirmSlot() {
    if (_selectedTime != null) {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      
      widget.onSlotSelected(dateTime);
      Navigator.pop(context);
    }
  }
}