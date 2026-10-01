import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/local_models.dart';
import '../models/models.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();

  static const String _userBoxName = 'users';
  static const String _styleBoxName = 'haircut_styles';
  static const String _slotBoxName = 'time_slots';
  static const String _appointmentBoxName = 'appointments';
  static const String _notificationBoxName = 'notifications';
  static const String _settingsBoxName = 'settings';

  late Box<LocalUser> _userBox;
  late Box<LocalHaircutStyle> _styleBox;
  late Box<LocalTimeSlot> _slotBox;
  late Box<LocalAppointment> _appointmentBox;
  late Box<LocalNotification> _notificationBox;
  late Box _settingsBox;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Hive is already initialized and adapters registered in main.dart
    // Just open boxes
    _userBox = await Hive.openBox<LocalUser>(_userBoxName);
    _styleBox = await Hive.openBox<LocalHaircutStyle>(_styleBoxName);
    _slotBox = await Hive.openBox<LocalTimeSlot>(_slotBoxName);
    _appointmentBox = await Hive.openBox<LocalAppointment>(_appointmentBoxName);
    _notificationBox = await Hive.openBox<LocalNotification>(_notificationBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);

    _isInitialized = true;
  }

  // ============ USER OPERATIONS ============

  Future<LocalUser?> getUserByEmail(String email) async {
    try {
      return _userBox.values.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<LocalUser?> getUserById(String id) async {
    return _userBox.get(id);
  }

  Future<LocalUser> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    String? address,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final passwordHash = _hashPassword(password);
    final now = DateTime.now();

    final user = LocalUser(
      id: id,
      name: name,
      email: email,
      passwordHash: passwordHash,
      role: role == UserRole.barber ? 'barber' : 'client',
      phone: phone,
      address: address,
      createdAt: now,
    );

    await _userBox.put(id, user);
    return user;
  }

  Future<bool> verifyPassword(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user == null) return false;
    return user.passwordHash == _hashPassword(password);
  }

  Future<void> updateUser(LocalUser user) async {
    await _userBox.put(user.id, user);
  }

  Future<void> deleteUser(String id) async {
    await _userBox.delete(id);
  }

  List<LocalUser> getAllUsers() {
    return _userBox.values.toList();
  }

  // ============ HAIRCUT STYLES ============

  List<LocalHaircutStyle> getAllStyles() {
    return _styleBox.values.toList();
  }

  Future<List<LocalHaircutStyle>> getStylesForBarber(String barberId) async {
    return _styleBox.values
        .where((s) => s.barberId == barberId)
        .toList();
  }

  Future<LocalHaircutStyle> addStyle(LocalHaircutStyle style) async {
    await _styleBox.put(style.id, style);
    return style;
  }

  Future<void> updateStyle(LocalHaircutStyle style) async {
    await _styleBox.put(style.id, style);
  }

  Future<void> deleteStyle(String id) async {
    await _styleBox.delete(id);
  }

  // ============ TIME SLOTS ============

  List<LocalTimeSlot> getAllSlots() {
    return _slotBox.values.toList();
  }

  Future<List<LocalTimeSlot>> getSlotsForBarber(String barberId) async {
    return _slotBox.values
        .where((s) => s.barberId == barberId)
        .toList();
  }

  Future<List<LocalTimeSlot>> getAvailableSlotsForBarber(String barberId) async {
    return _slotBox.values
        .where((s) => s.barberId == barberId && !s.isBooked)
        .toList();
  }

  Future<LocalTimeSlot> addSlot(LocalTimeSlot slot) async {
    await _slotBox.put(slot.id, slot);
    return slot;
  }

  Future<void> updateSlot(LocalTimeSlot slot) async {
    await _slotBox.put(slot.id, slot);
  }

  Future<void> deleteSlot(String id) async {
    await _slotBox.delete(id);
  }

  // ============ APPOINTMENTS ============

  Future<List<LocalAppointment>> getAppointmentsForUser(String userId, UserRole role) async {
    if (role == UserRole.client) {
      return _appointmentBox.values
          .where((a) => a.clientId == userId)
          .toList();
    } else {
      return _appointmentBox.values
          .where((a) => a.barberId == userId)
          .toList();
    }
  }

  Future<LocalAppointment> addAppointment(LocalAppointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
    return appointment;
  }

  List<LocalAppointment> getAllAppointments() {
    return _appointmentBox.values.toList();
  }

  Future<void> updateAppointment(LocalAppointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
  }

  Future<void> deleteAppointment(String id) async {
    await _appointmentBox.delete(id);
  }

  // ============ NOTIFICATIONS ============

  Future<List<LocalNotification>> getNotificationsForUser(String userId) async {
    return _notificationBox.values
        .where((n) => n.userId == userId)
        .toList();
  }

  Future<LocalNotification> addNotification(LocalNotification notification) async {
    await _notificationBox.put(notification.id, notification);
    return notification;
  }

  List<LocalNotification> getAllNotifications() {
    return _notificationBox.values.toList();
  }

  Future<void> updateNotification(LocalNotification notification) async {
    await _notificationBox.put(notification.id, notification);
  }

  // ============ SETTINGS ============

  Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key) {
    return _settingsBox.get(key) as T?;
  }

  // ============ SYNC OPERATIONS ============

  Future<List<LocalUser>> getUnsyncedUsers() async {
    return _userBox.values.where((u) => !u.isSynced).toList();
  }

  Future<List<LocalHaircutStyle>> getUnsyncedStyles() async {
    return _styleBox.values.where((s) => !s.isSynced).toList();
  }

  Future<List<LocalTimeSlot>> getUnsyncedSlots() async {
    return _slotBox.values.where((s) => !s.isSynced).toList();
  }

  Future<List<LocalAppointment>> getUnsyncedAppointments() async {
    return _appointmentBox.values.where((a) => !a.isSynced).toList();
  }

  Future<List<LocalNotification>> getUnsyncedNotifications() async {
    return _notificationBox.values.where((n) => !n.isSynced).toList();
  }

  // ============ HELPERS ============

  /// Recherche sécurisée : renvoie `null` si aucun élément ne correspond
  /// (évite l'erreur de type de `firstWhere(orElse: () => null)`).
  static T? findByOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  String _hashPassword(String password) {
    // Simple hash for local storage (in production, use bcrypt or similar)
    return password.hashCode.toString();
  }

  Future<void> clearAll() async {
    await _userBox.clear();
    await _styleBox.clear();
    await _slotBox.clear();
    await _appointmentBox.clear();
    await _notificationBox.clear();
  }

  Future<void> close() async {
    await _userBox.close();
    await _styleBox.close();
    await _slotBox.close();
    await _appointmentBox.close();
    await _notificationBox.close();
    await _settingsBox.close();
    _isInitialized = false;
  }
}