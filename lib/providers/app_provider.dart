import 'package:flutter/material.dart';
import '../models/models.dart';

class AppProvider extends ChangeNotifier {
  AppUser? _currentUser;
  List<AppUser> _users = [];
  List<HaircutStyle> _haircutStyles = [];
  List<TimeSlot> _timeSlots = [];
  List<Appointment> _appointments = [];
  List<AppNotification> _notifications = [];

  // Getters
  AppUser? get currentUser => _currentUser;
  List<AppUser> get barbers => _users.where((u) => u.role == UserRole.barber).toList();
  List<HaircutStyle> get haircutStyles => _haircutStyles;
  List<TimeSlot> get timeSlots => _timeSlots;
  List<Appointment> get appointments => _appointments;
  List<AppNotification> get notifications => _notifications.where((n) => n.userId == _currentUser?.id).toList();

  bool get isAuthenticated => _currentUser != null;
  bool get isBarber => _currentUser?.role == UserRole.barber;
  bool get isClient => _currentUser?.role == UserRole.client;

  // Initialisation avec des données de test
  AppProvider() {
    _initializeTestData();
  }

  void _initializeTestData() {
    // Coiffeurs de test
    _users = [
      AppUser(
        id: 'barber1',
        name: 'Jean Dupont',
        email: 'jean@coiffpro.com',
        password: '123456',
        role: UserRole.barber,
        phone: '06 12 34 56 78',
        address: '15 Rue de la Coiffure, Paris',
      ),
      AppUser(
        id: 'barber2',
        name: 'Marie Martin',
        email: 'marie@coiffpro.com',
        password: '123456',
        role: UserRole.barber,
        phone: '06 98 76 54 32',
        address: '8 Avenue des Styles, Lyon',
      ),
    ];

    // Coiffures de test
    _haircutStyles = [
      HaircutStyle(
        id: 'style1',
        barberId: 'barber1',
        name: 'Coupe Moderne',
        description: 'Une coupe tendance et élégante',
        price: 25.0,
        imageUrl: 'https://example.com/haircut1.jpg',
      ),
      HaircutStyle(
        id: 'style2',
        barberId: 'barber1',
        name: 'Dégradé Américain',
        description: 'Coupe dégradée style américain',
        price: 30.0,
        imageUrl: 'https://example.com/haircut2.jpg',
      ),
      HaircutStyle(
        id: 'style3',
        barberId: 'barber2',
        name: 'Coiffure Féminine',
        description: 'Brushing et mise en plis',
        price: 35.0,
        imageUrl: 'https://example.com/haircut3.jpg',
      ),
    ];

    // Créneaux de test
    _generateTestSlots();
  }

  void _generateTestSlots() {
    _timeSlots.clear();
    final now = DateTime.now();
    
    for (final barber in barbers) {
      for (int day = 0; day < 7; day++) {
        final date = now.add(Duration(days: day));
        
        // Créneaux de 9h à 18h
        for (int hour = 9; hour < 18; hour++) {
          _timeSlots.add(
            TimeSlot(
              id: 'slot_${barber.id}_${day}_$hour',
              barberId: barber.id,
              dateTime: DateTime(date.year, date.month, date.day, hour),
            ),
          );
        }
      }
    }
  }

  // Authentification
  String? login(String email, String password) {
    try {
      final user = _users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Email ou mot de passe incorrect';
    }
  }

  String? register(String name, String email, String phone, String password, UserRole role) {
    if (_users.any((u) => u.email == email)) {
      return 'Email déjà utilisé';
    }

    final user = AppUser(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
    );

    _users.add(user);
    _currentUser = user;
    
    // Si c'est un coiffeur, générer ses créneaux
    if (role == UserRole.barber) {
      _generateSlotsForBarber(user.id);
    }
    
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Gestion du profil
  void updateProfile(AppUser updatedUser) {
    final index = _users.indexWhere((u) => u.id == updatedUser.id);
    if (index != -1) {
      _users[index] = updatedUser;
      if (_currentUser?.id == updatedUser.id) {
        _currentUser = updatedUser;
      }
      notifyListeners();
    }
  }

  // Coiffures
  List<HaircutStyle> stylesForBarber(String barberId) {
    return _haircutStyles.where((s) => s.barberId == barberId).toList();
  }

  void addHaircutStyle(HaircutStyle style) {
    _haircutStyles.add(style);
    notifyListeners();
  }

  void updateHaircutStyle(HaircutStyle style) {
    final index = _haircutStyles.indexWhere((s) => s.id == style.id);
    if (index != -1) {
      _haircutStyles[index] = style;
      notifyListeners();
    }
  }

  void deleteHaircutStyle(String styleId) {
    _haircutStyles.removeWhere((s) => s.id == styleId);
    notifyListeners();
  }

  // Créneaux
  List<TimeSlot> availableSlotsForBarber(String barberId) {
    return _timeSlots
        .where((s) => s.barberId == barberId && !s.isBooked)
        .toList();
  }

  List<TimeSlot> get allAvailableSlots {
    return _timeSlots
        .where((s) => !s.isBooked)
        .toList();
  }

  void _generateSlotsForBarber(String barberId) {
    final now = DateTime.now();
    
    for (int day = 0; day < 7; day++) {
      final date = now.add(Duration(days: day));
      
      for (int hour = 9; hour < 18; hour++) {
        _timeSlots.add(
          TimeSlot(
            id: 'slot_${barberId}_${day}_$hour',
            barberId: barberId,
            dateTime: DateTime(date.year, date.month, date.day, hour),
          ),
        );
      }
    }
  }

  void addTimeSlot(TimeSlot slot) {
    _timeSlots.add(slot);
    notifyListeners();
  }

  void deleteTimeSlot(String slotId) {
    _timeSlots.removeWhere((s) => s.id == slotId);
    notifyListeners();
  }

  // Rendez-vous
  String? bookAppointment({
    required String styleId,
    required String slotId,
  }) {
    if (_currentUser == null) return 'Vous devez être connecté';
    if (_currentUser!.role != UserRole.client) return 'Seuls les clients peuvent réserver';

    final style = _haircutStyles.firstWhere((s) => s.id == styleId);
    final slot = _timeSlots.firstWhere((s) => s.id == slotId);
    final barber = _users.firstWhere((u) => u.id == slot.barberId);

    if (slot.isBooked) return 'Ce créneau n\'est plus disponible';

    final appointment = Appointment(
      id: 'app_${DateTime.now().millisecondsSinceEpoch}',
      clientId: _currentUser!.id,
      clientName: _currentUser!.name,
      barberId: barber.id,
      barberName: barber.name,
      slotId: slotId,
      dateTime: slot.dateTime,
      styleId: styleId,
      styleName: style.name,
      price: style.price,
    );

    _appointments.add(appointment);
    slot.isBooked = true;

    // Notification pour le coiffeur
    _addNotification(
      userId: barber.id,
      title: 'Nouveau rendez-vous',
      message: '${_currentUser!.name} souhaite réserver un rendez-vous',
      type: NotificationType.appointment,
      appointmentId: appointment.id,
    );

    notifyListeners();
    return null;
  }

  List<Appointment> getClientAppointments() {
    if (_currentUser == null) return [];
    return _appointments.where((a) => a.clientId == _currentUser!.id).toList();
  }

  List<Appointment> getBarberAppointments() {
    if (_currentUser == null) return [];
    return _appointments.where((a) => a.barberId == _currentUser!.id).toList();
  }

  void updateAppointmentStatus(String appointmentId, AppointmentStatus status) {
    final index = _appointments.indexWhere((a) => a.id == appointmentId);
    if (index != -1) {
      _appointments[index].status = status;

      final appointment = _appointments[index];
      String message = '';
      
      switch (status) {
        case AppointmentStatus.accepted:
          message = 'Votre rendez-vous a été accepté';
          break;
        case AppointmentStatus.rejected:
          message = 'Votre rendez-vous a été refusé';
          break;
        case AppointmentStatus.cancelled:
          message = 'Le rendez-vous a été annulé';
          // Libérer le créneau
          final slot = _timeSlots.firstWhere((s) => s.id == appointment.slotId);
          slot.isBooked = false;
          break;
        default:
          break;
      }

      if (message.isNotEmpty) {
        _addNotification(
          userId: appointment.clientId,
          title: 'Mise à jour rendez-vous',
          message: message,
          type: NotificationType.validation,
          appointmentId: appointmentId,
        );
      }

      notifyListeners();
    }
  }

  void cancelAppointment(String appointmentId) {
    updateAppointmentStatus(appointmentId, AppointmentStatus.cancelled);
  }

  // Statistiques pour coiffeur
  Map<String, dynamic> getBarberStats() {
    if (_currentUser?.role != UserRole.barber) return {};

    final barberAppointments = getBarberAppointments();
    final now = DateTime.now();
    final thisMonth = barberAppointments.where((a) => 
      a.dateTime.year == now.year && 
      a.dateTime.month == now.month &&
      a.status == AppointmentStatus.accepted
    ).toList();

    final totalEarnings = thisMonth.fold(0.0, (sum, a) => sum + a.price);
    
    return {
      'totalAppointments': barberAppointments.length,
      'monthlyAppointments': thisMonth.length,
      'monthlyEarnings': totalEarnings,
      'pendingAppointments': barberAppointments.where((a) => a.status == AppointmentStatus.pending).length,
    };
  }

  // Notifications
  void _addNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? appointmentId,
  }) {
    final notification = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      message: message,
      type: type,
      appointmentId: appointmentId,
    );

    _notifications.add(notification);
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  int get unreadNotificationsCount {
    return notifications.where((n) => !n.isRead).length;
  }
}