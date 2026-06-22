import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:om_sdk/om_sdk.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class BookingScreen extends StatefulWidget {
  final HaircutStyle style;
  
  const BookingScreen({super.key, required this.style});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  TimeSlot? _selectedSlot;
  bool _isLoading = false;
  bool _isProcessingPayment = false;

  void _confirmBooking() async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un créneau'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<AppProvider>();
    final error = provider.bookAppointment(
      styleId: widget.style.id,
      slotId: _selectedSlot!.id,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      final appointment = provider.getClientAppointments().lastWhere(
        (a) => a.slotId == _selectedSlot!.id && a.styleId == widget.style.id,
      );

      _showPaymentDialog(appointment);
    }
  }

  void _showPaymentDialog(Appointment appointment) {
    final phoneController = TextEditingController(text: context.read<AppProvider>().currentUser?.phone ?? '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('Effectuer le paiement', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Montant à payer : ${appointment.price.toStringAsFixed(0)} FCFA',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Numéro Orange Money',
                labelStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: kPrimaryColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isProcessingPayment
                ? null
                : () {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Paiement annulé'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
            child: const Text('Annuler', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: _isProcessingPayment
                ? null
                : () async {
                    final phone = phoneController.text.trim();
                    if (phone.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez saisir votre numéro Orange Money'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);
                    await _performPayment(
                      appointmentId: appointment.id,
                      amount: appointment.price,
                      phoneNumber: phone,
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: kGoldColor,
              foregroundColor: kPrimaryColor,
            ),
            child: _isProcessingPayment
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: kPrimaryColor,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Effectuer le paiement',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _performPayment({
    required String appointmentId,
    required double amount,
    required String phoneNumber,
  }) async {
    if (OMConfig.clientId.isEmpty ||
        OMConfig.clientSecret.isEmpty ||
        OMConfig.callbackUrl.isEmpty) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: kCardColor,
          title: const Text('Paiement non configuré', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Configurez les identifiants Orange Money dans OMConfig.init avant de payer.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: kGoldColor)),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isProcessingPayment = true);

    try {
      final transaction = await OMMoneyService().sendMoney(
        amount: amount.toStringAsFixed(0),
        phoneNumber: phoneNumber,
        transactionId: 'coiffpro_$appointmentId',
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: kCardColor,
          title: const Text('Paiement lancé', style: TextStyle(color: Colors.white)),
          content: Text(
            transaction.paymentUrl == null || transaction.paymentUrl!.isEmpty
                ? transaction.message
                : 'Suivez la procédure Orange Money pour finaliser le paiement.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kGoldColor,
                foregroundColor: kPrimaryColor,
              ),
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: kCardColor,
          title: const Text('Échec du paiement', style: TextStyle(color: Colors.white)),
          content: Text(
            'Impossible de lancer le paiement. Vérifiez vos identifiants Orange Money et réessayez.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: kGoldColor)),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingPayment = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final slots = provider.availableSlotsForBarber(widget.style.barberId);
    final barber = provider.barbers.firstWhere((b) => b.id == widget.style.barberId);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Réserver un rendez-vous', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Détails de la coiffure
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Image de la coiffure
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: StyleImage(
                        imageUrl: widget.style.imageUrl,
                        isLocalPath: widget.style.isLocalPath,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.style.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [kGoldColor, kGoldColor.withOpacity(0.7)],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  barber.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: kPrimaryColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              barber.name,
                              style: const TextStyle(color: kGoldColor, fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.style.description,
                          style: const TextStyle(color: Colors.white60, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [kGoldColor, kGoldColor.withOpacity(0.8)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${widget.style.price.toStringAsFixed(0)} FCFA',
                            style: const TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Titre sélection créneau
            const Row(
              children: [
                Icon(Icons.schedule, color: kGoldColor, size: 24),
                SizedBox(width: 8),
                Text(
                  'Choisissez votre créneau',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Liste des créneaux
            if (slots.isEmpty) 
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: kCardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.event_busy, color: Colors.white38, size: 64),
                    SizedBox(height: 16),
                    Text(
                      'Aucun créneau disponible',
                      style: TextStyle(color: Colors.white60, fontSize: 18),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Le coiffeur n a pas encore publie ses disponibilites',
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              _buildSlotsGrid(slots),

            const SizedBox(height: 32),

            // Récapitulatif
            if (_selectedSlot != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kGoldColor.withOpacity(0.1), kGoldColor.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kGoldColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Récapitulatif de votre réservation',
                      style: TextStyle(
                        color: kGoldColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Coiffure', widget.style.name),
                    _buildSummaryRow('Coiffeur', barber.name),
                    _buildSummaryRow(
                      'Date', 
                      DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(_selectedSlot!.dateTime),
                    ),
                    _buildSummaryRow(
                      'Heure', 
                      DateFormat('HH:mm').format(_selectedSlot!.dateTime),
                    ),
                    _buildSummaryRow('Prix', '${widget.style.price.toStringAsFixed(0)} FCFA'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Bouton de confirmation
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedSlot == null || _isLoading ? null : _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGoldColor,
                  disabledBackgroundColor: kGoldColor.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading 
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: kPrimaryColor,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _selectedSlot == null 
                        ? 'Sélectionnez un créneau'
                        : 'Confirmer la réservation',
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              ),
            ),

            const SizedBox(height: 20),

            // Note informative
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Information importante',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Votre demande sera envoyée au coiffeur qui la validera dans les plus brefs délais. Vous recevrez une notification de confirmation.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsGrid(List<TimeSlot> slots) {
    final fmt = DateFormat('EEE dd MMM', 'fr_FR');
    final fmtTime = DateFormat('HH:mm');

    // Grouper les créneaux par jour
    final Map<String, List<TimeSlot>> groupedSlots = {};
    for (final slot in slots) {
      final dateKey = fmt.format(slot.dateTime);
      groupedSlots.putIfAbsent(dateKey, () => []).add(slot);
    }

    return Column(
      children: groupedSlots.entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête du jour
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [kGoldColor, kGoldColor.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${entry.value.length} créneau${entry.value.length > 1 ? 'x' : ''}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Créneaux du jour
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: entry.value.map((slot) {
                  final isSelected = _selectedSlot?.id == slot.id;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSlot = slot),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: isSelected 
                          ? LinearGradient(colors: [kGoldColor, kGoldColor.withOpacity(0.8)])
                          : null,
                        color: isSelected ? null : Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: isSelected ? kGoldColor : Colors.green.shade700,
                          width: 2,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: kGoldColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ] : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: isSelected ? kPrimaryColor : Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            fmtTime.format(slot.dateTime),
                            style: TextStyle(
                              color: isSelected ? kPrimaryColor : Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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
    );
  }
}