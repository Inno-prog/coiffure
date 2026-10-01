import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';

/// Picker de créneau (date + heure) affiché en bottom sheet.
///
/// - La partie hauteur est calculée avec des `constraints` souples (jamais de
///   hauteur fixe) afin d'éliminer les débordements (RenderFlex overflow).
/// - L'heure est choisie via l'horloge analogique native Material
///   (`showTimePicker`).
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
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    // Par défaut : prochain créneau de 30 min, ramené au créneau d'ouverture (09:00).
    final rounded = TimeOfDay(hour: now.hour, minute: now.minute < 30 ? 0 : 30);
    _selectedTime = rounded.hour < 9
        ? const TimeOfDay(hour: 9, minute: 0)
        : rounded;
  }

  DateTime get _selectedDateTime => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  bool get _isPast => _selectedDateTime.isBefore(DateTime.now());

  bool get _isAlreadyBooked => widget.existingSlots.any(
    (slot) =>
        slot.year == _selectedDate.year &&
        slot.month == _selectedDate.month &&
        slot.day == _selectedDate.day &&
        slot.hour == _selectedTime.hour &&
        slot.minute == _selectedTime.minute,
  );

  bool get _isSlotValid => !_isPast && !_isAlreadyBooked;

  String get _statusLabel {
    if (_isAlreadyBooked) return 'Créneau déjà pris';
    if (_isPast) return 'Créneau dans le passé';
    return 'Créneau disponible';
  }

  Color get _statusColor {
    if (_isAlreadyBooked) return Colors.redAccent;
    if (_isPast) return Colors.orangeAccent;
    return kPrimaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.92;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          // Le padding dépend de la taille d'écran : sur les petits écrans on
          // réduit les marges pour garder de la place au calendrier.
          padding: EdgeInsets.symmetric(
            horizontal: media.size.width < 360 ? 12 : 20,
            vertical: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHandle(),
              const SizedBox(height: 12),
              _buildHeader(),
              const SizedBox(height: 12),
              Flexible(child: _buildCalendar()),
              const SizedBox(height: 16),
              _buildTimeCard(),
              const SizedBox(height: 16),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: kBorderColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Créer un créneau',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: kTextPrimaryColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: kTextSecondaryColor),
          tooltip: 'Fermer',
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    final year = _selectedDate.year;
    final month = _selectedDate.month;
    final today = DateTime.now();
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final weekdayOfFirstDay = DateTime(year, month, 1).weekday;
    final leadingEmpty = weekdayOfFirstDay - 1;
    final itemCount = leadingEmpty + daysInMonth;
    final lastDate = DateTime(today.year, today.month, today.day);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _selectedDate = DateTime(year, month - 1, 1);
                }),
                icon: const Icon(Icons.chevron_left, color: kTextPrimaryColor),
                tooltip: 'Mois précédent',
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy', 'fr_FR').format(_selectedDate),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _selectedDate = DateTime(year, month + 1, 1);
                }),
                icon: const Icon(Icons.chevron_right, color: kTextPrimaryColor),
                tooltip: 'Mois suivant',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: const ['L', 'M', 'M', 'J', 'V', 'S', 'D']
                .map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: kTextSecondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          // Grille : hauteur intrinsèque (pas de Expanded dans un parent
          // flexible) afin de ne jamais provoquer d'overflow.
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 1.05,
            ),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              final dayNumber = index - leadingEmpty + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }

              final dayDate = DateTime(year, month, dayNumber);
              final isToday = dayDate.year == today.year &&
                  dayDate.month == today.month &&
                  dayDate.day == today.day;
              final isSelected = dayDate.year == _selectedDate.year &&
                  dayDate.month == _selectedDate.month &&
                  dayDate.day == _selectedDate.day;
              final isPast = dayDate.isBefore(lastDate);

              return InkWell(
                onTap: isPast
                    ? null
                    : () => setState(() => _selectedDate = dayDate),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kPrimaryColor
                        : isToday
                            ? kPrimaryColor.withOpacity(0.3)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: isToday && !isSelected
                        ? Border.all(color: kPrimaryColor)
                        : null,
                  ),
                  child: Text(
                    dayNumber.toString(),
                    style: TextStyle(
                      color: isPast
                          ? kBorderColor
                          : isSelected
                              ? kPrimaryColor
                              : kTextPrimaryColor,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard() {
    final dateLabel = DateFormat('EEE dd MMM yyyy', 'fr_FR')
        .format(_selectedDate)
        .toUpperCase();
    final timeLabel =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPrimaryColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text(
                '⏰ Horaire',
                style: TextStyle(
                  color: kPrimaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  _statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              timeLabel,
              style: const TextStyle(
                color: kPrimaryColor,
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dateLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time, size: 18),
              label: const Text("Changer l'heure"),
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimaryColor,
                side: BorderSide(color: kPrimaryColor.withOpacity(0.6)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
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
              style: TextStyle(color: kTextSecondaryColor),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSlotValid ? _confirmSlot : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              disabledBackgroundColor: kBorderColor,
              foregroundColor: Colors.white,
              disabledForegroundColor: kTextMutedColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              _isSlotValid ? 'Confirmer' : 'Indisponible',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _isSlotValid ? kPrimaryColor : kTextSecondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Ouvre l'horloge analogique Material native et applique l'heure choisie.
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: "Choisir l'heure du créneau",
      cancelText: 'Annuler',
      confirmText: 'Valider',
      builder: (context, child) {
        return Theme(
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
            // Évite les débordements sur très petits écrans.
            data: MediaQuery.of(context).copyWith(
              alwaysUse24HourFormat: true,
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _confirmSlot() {
    if (!_isSlotValid) return;
    widget.onSlotSelected(_selectedDateTime);
    Navigator.pop(context);
  }
}
