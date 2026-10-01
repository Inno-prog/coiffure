import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient _client;

  Future<void> initialize() async {
    _client = Supabase.instance.client;
    await _runMigrations();
  }

  Future<void> _runMigrations() async {
    try {
      final result = await _client.rpc('run_coiffpro_migrations');
      // ignore: avoid_print
      print('Supabase migration check: $result');
    } catch (e) {
      // ignore: avoid_print
      print(
        'Supabase migration RPC failed: run_coiffpro_migrations not available or migrations failed. '
        'Vous devrez créer les tables/func côté Supabase: $e',
      );
    }
  }

  SupabaseClient get client => _client;

  // Auth methods
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
    String? address,
  }) async {
    final data = <String, dynamic>{
      'name': name,
      'role': role,
    };

    final cleanedPhone = phone?.trim();
    if (cleanedPhone != null && cleanedPhone.isNotEmpty) {
      data['phone'] = cleanedPhone;
    }

    final cleanedAddress = address?.trim();
    if (cleanedAddress != null && cleanedAddress.isNotEmpty) {
      data['address'] = cleanedAddress;
    }

    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Auth Google (OAuth) via Supabase.
  /// Retourne [String] non-null en cas d’erreur (message), sinon null.
  Future<String?> signInWithGoogle({required role}) async {
    try {
      // NOTE: la redirection OAuth dépend de la config Supabase/DeepLink.
      // Le mieux est d’utiliser l’URL de callback configurée côté Supabase.
      // Si vous n’avez pas encore de deep link, utilisez une redirection
      // standard (le lib/ supabase peut l’associer via setup web/mobile).
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.flutter://login-callback',
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<User?> getCurrentUser() async {
    final session = _client.auth.currentSession;
    if (session != null) {
      return session.user;
    }
    return null;
  }

  // Barber / User methods
  Future<List<Map<String, dynamic>>> getBarbers() async {
    final response =
        await _client.from('profiles').select().eq('role', 'barber');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response =
        await _client.from('profiles').select().eq('id', userId).maybeSingle();
    if (response == null) return null;
    return Map<String, dynamic>.from(response);
  }

  // Haircut styles
  Future<List<Map<String, dynamic>>> getStylesForBarber(String barberId) async {
    try {
      final response = await _client
          .from('haircut_styles')
          .select()
          .eq('barber_id', barberId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      // ignore: avoid_print
      print('getStylesForBarber failed: $e');
      return const [];
    }
  }

  Future<Map<String, dynamic>> addHaircutStyle({
    required String barberId,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
  }) async {
    try {
      final response = await _client
          .from('haircut_styles')
          .insert({
            'barber_id': barberId,
            'name': name,
            'description': description,
            'price': price,
            'image_url': imageUrl,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      return Map<String, dynamic>.from(response);
    } catch (e) {
      // ignore: avoid_print
      print('addHaircutStyle failed: $e');
      return const {};
    }
  }

  Future<void> updateHaircutStyle(
      String styleId, Map<String, dynamic> updates) async {
    await _client.from('haircut_styles').update(updates).eq('id', styleId);
  }

  Future<void> deleteHaircutStyle(String styleId) async {
    await _client.from('haircut_styles').delete().eq('id', styleId);
  }

  // Time slots
  Future<List<Map<String, dynamic>>> getAvailableSlotsForBarber(
      String barberId) async {
    try {
      final response = await _client
          .from('time_slots')
          .select()
          .eq('barber_id', barberId)
          .eq('is_booked', false)
          .order('date_time', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      // ignore: avoid_print
      print('getAvailableSlotsForBarber failed: $e');
      return const [];
    }
  }

  Future<Map<String, dynamic>> addTimeSlot({
    required String barberId,
    required DateTime dateTime,
  }) async {
    try {
      final response = await _client
          .from('time_slots')
          .insert({
            'barber_id': barberId,
            'date_time': dateTime.toIso8601String(),
            'is_booked': false,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      return Map<String, dynamic>.from(response);
    } catch (e) {
      // ignore: avoid_print
      print('addTimeSlot failed: $e');
      return const {};
    }
  }

  Future<void> deleteTimeSlot(String slotId) async {
    if (slotId.trim().isEmpty) {
      // évite l’erreur Postgres "invalid input syntax for type uuid: \"\""
      return;
    }
    await _client.from('time_slots').delete().eq('id', slotId);
  }

  // Appointments
  Future<Map<String, dynamic>> bookAppointment({
    required String clientId,
    required String clientName,
    required String barberId,
    required String barberName,
    required String slotId,
    required DateTime dateTime,
    required String styleId,
    required String styleName,
    required double price,
  }) async {
    try {
      final response = await _client
          .from('appointments')
          .insert({
            'client_id': clientId,
            'client_name': clientName,
            'barber_id': barberId,
            'barber_name': barberName,
            'slot_id': slotId,
            'date_time': dateTime.toIso8601String(),
            'style_id': styleId,
            'style_name': styleName,
            'price': price,
            'status': 'pending',
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      await _client
          .from('time_slots')
          .update({'is_booked': true}).eq('id', slotId);

      return Map<String, dynamic>.from(response);
    } catch (e) {
      // ignore: avoid_print
      print('bookAppointment failed: $e');
      return const {};
    }
  }

  Future<List<Map<String, dynamic>>> getClientAppointments(
      String clientId) async {
    final response = await _client
        .from('appointments')
        .select()
        .eq('client_id', clientId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getBarberAppointments(
      String barberId) async {
    final response = await _client
        .from('appointments')
        .select()
        .eq('barber_id', barberId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateAppointmentStatus(
      String appointmentId, String status) async {
    await _client
        .from('appointments')
        .update({'status': status}).eq('id', appointmentId);
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await updateAppointmentStatus(appointmentId, 'cancelled');
  }

  // Notifications
  Future<Map<String, dynamic>> addNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? appointmentId,
  }) async {
    final response = await _client
        .from('notifications')
        .insert({
          'user_id': userId,
          'title': title,
          'message': message,
          'type': type,
          if (appointmentId != null) 'appointment_id': appointmentId,
          'is_read': false,
          'created_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();
    return Map<String, dynamic>.from(response);
  }

  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    final response = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }

  Future<int> getUnreadNotificationsCount(String userId) async {
    final response = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .eq('is_read', false);
    return (response as List).length;
  }
}
