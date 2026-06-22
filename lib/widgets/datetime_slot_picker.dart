import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';

class DateTimeSlotPicker extends StatefulWidget {
  final Function(DateTime) onSlotSelected;
  final List<DateTime> existingSlots;
  
  const DateTimeSlotPicker({
    super.key,
    required this.onSlotSelected,
    required this.existingSlots,
  });

  @override
  State<DateTimeSlotPicker> createState() => _DateTimeSlotPickerState();
}

class _DateTimeSlotPickerState extends State<DateTimeSlotPicker> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  
  final List<TimeOfDay> _availableTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 8, minute: 30),
    const TimeOfDay(hour: 9, minute: 0),
    const TimeOfDay(hour: 9, minute: 30),
    const TimeOfDay(hour: 10, minute: 0),
    const TimeOfDay(hour: 10, minute: 30),
    const TimeOfDay(hour: 11, minute: 0),
    const TimeOfDay(hour: 11, minute: 30),
    const TimeOfDay(hour: 14, minute: 0),
    const TimeOfDay(hour: 14, minute: 30),
    const TimeOfDay(hour: 15, minute: 0),
    const TimeOfDay(hour: 15, minute: 30),
    const TimeOfDay(hour: 16, minute: 0),
    const TimeOfDay(hour: 16, minute: 30),
    const TimeOfDay(hour: 17, minute: 0),
    const TimeOfDay(hour: 17, minute: 30),
    const TimeOfDay(hour: 18, minute: 0),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Text(
                  'Créer un créneau',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white54),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Row(
              children: [
                // Calendrier (côté gauche)
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.only(left: 20, bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kGoldColor.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📅 Sélectionner la date',
                          style: TextStyle(
                            color: kGoldColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _buildCalendar(),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Horloge (côté droit)
                Expanded(
                  flex: 2,
                  child: Container(
                    margin: const EdgeInsets.only(right: 20, bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kGoldColor.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '⏰ Choisir l\'heure',
                          style: TextStyle(
                            color: kGoldColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _buildTimePicker(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Aperçu et boutons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                // Aperçu du créneau sélectionné
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kGoldColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kGoldColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Créneau sélectionné',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: kGoldColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('EEE dd MMM yyyy', 'fr_FR').format(_selectedDate),
                            style: const TextStyle(
                              color: kGoldColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.access_time,
                            color: kGoldColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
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
                const SizedBox(height: 16),
                
                // Boutons d'action
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white38),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Annuler',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSlotAvailable() ? _confirmSlot : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSlotAvailable() ? kGoldColor : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          _isSlotAvailable() ? 'Confirmer' : 'Déjà pris',
                          style: TextStyle(
                            color: _isSlotAvailable() ? kPrimaryColor : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final now = DateTime.now();
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final firstDayOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final weekdayOfFirstDay = firstDayOfMonth.weekday;
    
    return Column(
      children: [
        // Navigation mois
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => setState(() {
                _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
              }),
              icon: const Icon(Icons.chevron_left, color: Colors.white),
            ),
            Text(
              DateFormat('MMMM yyyy', 'fr_FR').format(_selectedDate),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: () => setState(() {
                _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
              }),
              icon: const Icon(Icons.chevron_right, color: Colors.white),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Jours de la semaine
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['L', 'M', 'M', 'J', 'V', 'S', 'D'].map((day) {
            return Text(
              day,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            );
          }).toList(),
        ),
        
        const SizedBox(height: 8),
        
        // Grille du calendrier
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: 42, // 6 semaines
            itemBuilder: (context, index) {
              final dayNumber = index - weekdayOfFirstDay + 2;
              
              if (dayNumber <= 0 || dayNumber > daysInMonth) {
                return const SizedBox(); // Jours vides
              }
              
              final dayDate = DateTime(_selectedDate.year, _selectedDate.month, dayNumber);
              final isToday = dayDate.year == now.year && 
                             dayDate.month == now.month && 
                             dayDate.day == now.day;
              final isSelected = dayDate.year == _selectedDate.year &&
                               dayDate.month == _selectedDate.month &&
                               dayDate.day == _selectedDate.day;
              final isPast = dayDate.isBefore(now.subtract(const Duration(days: 1)));
              
              return GestureDetector(
                onTap: isPast ? null : () => setState(() {
                  _selectedDate = dayDate;
                }),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kGoldColor
                        : isToday
                            ? kGoldColor.withOpacity(0.3)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday && !isSelected 
                        ? Border.all(color: kGoldColor) 
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      dayNumber.toString(),
                      style: TextStyle(
                        color: isPast
                            ? Colors.white24
                            : isSelected
                                ? kPrimaryColor
                                : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.2,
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
        final isPast = dateTime.isBefore(DateTime.now());
        
        return GestureDetector(
          onTap: (isAlreadyBooked || isPast) ? null : () => setState(() {
            _selectedTime = time;
          }),
          child: Container(
            decoration: BoxDecoration(
              color: (isAlreadyBooked || isPast)
                  ? Colors.grey.withOpacity(0.3)
                  : isSelected
                      ? kGoldColor
                      : kGoldColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: (isAlreadyBooked || isPast)
                    ? Colors.grey
                    : isSelected
                        ? kGoldColor
                        : kGoldColor.withOpacity(0.5),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: (isAlreadyBooked || isPast)
                          ? Colors.grey
                          : isSelected
                              ? kPrimaryColor
                              : kGoldColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  if (isAlreadyBooked)
                    Text(
                      'Pris',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 8,
                      ),
                    ),
                  if (isPast && !isAlreadyBooked)
                    Text(
                      'Passé',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 8,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool _isSlotAvailable() {
    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    
    final isPast = dateTime.isBefore(DateTime.now());
    final isAlreadyBooked = widget.existingSlots.any((slot) =>
      slot.year == dateTime.year &&
      slot.month == dateTime.month &&
      slot.day == dateTime.day &&
      slot.hour == dateTime.hour &&
      slot.minute == dateTime.minute
    );
    
    return !isPast && !isAlreadyBooked;
  }

  void _confirmSlot() {
    if (_isSlotAvailable()) {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      
      widget.onSlotSelected(dateTime);
    }
  }
}