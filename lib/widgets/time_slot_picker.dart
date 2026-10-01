import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';

/// Sélecteur de créneau (date + heure) en bottom sheet.
///
/// Version simplifiée de `DateTimeSlotPicker` : la date passe par le
/// `showDatePicker` natif, l'heure par l'horloge analogique `showTimePicker`.
/// Le contenu est housed dans une zone défilante et contrainte par
/// `BoxConstraints`, ce qui supprime tout débordement.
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
  late DateTime _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  DateTime? get _selectedDateTime {
    final time = _selectedTime;
    if (time == null) return null;
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      time.hour,
      time.minute,
    );
  }

  bool get _isValid {
    final dt = _selectedDateTime;
    if (dt == null || dt.isBefore(DateTime.now())) return false;
    return !widget.existingSlots.any(
      (slot) =>
          slot.year == dt.year &&
          slot.month == dt.month &&
          slot.day == dt.day &&
          slot.hour == dt.hour &&
          slot.minute == dt.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
      decoration: const BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kBorderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Créer un créneau',
                style: TextStyle(
                  color: kTextPrimaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildDateTile(context),
              const SizedBox(height: 16),
              _buildTimeButton(context),
              const SizedBox(height: 16),
              if (_selectedDateTime != null) _buildSummary(),
              const SizedBox(height: 24),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTile(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kPrimaryColor.withOpacity(0.5)),
      ),
      child: ListTile(
        leading: const Icon(Icons.calendar_today, color: kPrimaryColor),
        title: const Text(
          'Date',
          style: TextStyle(color: kTextSecondaryColor, fontSize: 14),
        ),
        subtitle: Text(
          DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(_selectedDate),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: kTextPrimaryColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(Icons.edit_calendar,
            color: kPrimaryColor, size: 20),
        onTap: () => _selectDate(context),
      ),
    );
  }

  Widget _buildTimeButton(BuildContext context) {
    final time = _selectedTime;
    final label = time == null
        ? "Choisir l'heure"
        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kPrimaryColor.withOpacity(0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Heure',
            style: TextStyle(color: kTextSecondaryColor, fontSize: 14),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                color: kPrimaryColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _selectTime(context),
              icon: const Icon(Icons.access_time, color: kPrimaryColor, size: 18),
              label: const Text(
                "Ouvrir l'horloge",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: kPrimaryColor),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: kPrimaryColor.withOpacity(0.6)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final dt = _selectedDateTime!;
    final valid = _isValid;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.schedule, color: kPrimaryColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Créneau sélectionné :',
                  style: TextStyle(color: kTextSecondaryColor, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('EEE dd MMM yyyy', 'fr_FR').format(dt)} à ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valid ? 'Disponible' : 'Créneau indisponible',
                  style: TextStyle(
                    color: valid ? kPrimaryColor : Colors.redAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: kTextMutedColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Annuler',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: kTextSecondaryColor),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isValid ? _confirmSlot : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              disabledBackgroundColor: kBorderColor,
              foregroundColor: Colors.white,
              disabledForegroundColor: kTextMutedColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              _isValid ? 'Confirmer' : 'Indisponible',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _isValid ? kPrimaryColor : kTextSecondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day)
          .add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: kPrimaryColor,
            surface: kCardColor,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _selectedTime = null;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final now = TimeOfDay.fromDateTime(DateTime.now());
    final roundedMinute = now.minute < 30 ? 0 : 30;
    final initial = _selectedTime ??
        TimeOfDay(
          hour: roundedMinute == 0 ? now.hour : now.hour,
          minute: roundedMinute,
        );

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: "Choisir l'heure du créneau",
      cancelText: 'Annuler',
      confirmText: 'Valider',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: kPrimaryColor,
            onPrimary: Colors.white,
            surface: kCardColor,
            onSurface: kTextPrimaryColor,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: kCardColor,
            dialBackgroundColor: kBorderColor,
            hourMinuteColor: kPrimaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      ),
    );

    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _confirmSlot() {
    final dt = _selectedDateTime;
    if (dt == null || !_isValid) return;
    widget.onSlotSelected(dt);
    Navigator.pop(context);
  }
}
