import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/local_database_service.dart';
import '../models/models.dart';
import '../models/local_models.dart';

class AppProvider extends ChangeNotifier {
  final SupabaseService _supabase = SupabaseService();
  final LocalDatabaseService _localDb = LocalDatabaseService();
  
  /// Compteur utilisé pour garantir des IDs locaux uniques même si deux
  /// créations ont lieu dans la même milliseconde.
  int _localIdCounter = 0;

  AppUser? _currentUser;
  List<AppUser> _users = [];
  List<HaircutStyle> _haircutStyles = [];
  List<TimeSlot> _timeSlots = [];
  List<Appointment> _appointments = [];
  List<AppNotification> _notifications = [];

  bool _isOnline = true;

  // Getters
  AppUser? get currentUser => _currentUser;
  List<AppUser> get barbers =>
      _users.where((u) => u.role == UserRole.barber).toList();
  List<HaircutStyle> get haircutStyles => _haircutStyles;
  List<TimeSlot> get timeSlots => _timeSlots;
  List<Appointment> get appointments => _appointments;
  List<AppNotification> get notifications =>
      _notifications.where((n) => n.userId == _currentUser?.id).toList();

  bool get isAuthenticated => _currentUser != null;
  bool get isBarber => _currentUser?.role == UserRole.barber;
  bool get isClient => _currentUser?.role == UserRole.client;
  bool get isOnline => _isOnline;

  Future<void> initialize() async {
    try {
      // Try to load user from local storage first (offline-first)
      await _loadCurrentUserFromLocal();

      // Load all data from local DB so it survives refresh/restart
      await _loadAllFromLocal();

      // Then try to sync with Supabase if online
      await _checkOnlineStatus();
      if (_isOnline) {
        await _syncWithSupabase();
      }
    } catch (e, stack) {
      print('AppProvider.initialize() error: $e');
      print('Stack trace: $stack');
      rethrow;
    }
  }

  /// Recharge l'intégralité des données depuis la base locale Hive.
  /// Appelée au démarrage ET après chaque connexion / inscription afin que
  /// les rendez-vous et notifications du nouvel utilisateur soient chargés
  /// (ils ne l'étaient pas si initialize() s'exécutait avant la connexion).
  Future<void> refreshLocalData() async {
    // Load all users (barbers + clients) from local DB
    _users = _localDb.getAllUsers().map((u) => u.toAppUser()).toList();

    // Load all haircut styles from local DB
    _haircutStyles =
        _localDb.getAllStyles().map((s) => s.toHaircutStyle()).toList();

    // Load all time slots from local DB
    _timeSlots = _localDb.getAllSlots().map((s) => s.toTimeSlot()).toList();

    // Load appointments and notifications for the current user
    if (_currentUser != null) {
      // Lecture directe du box pour ne pas déclencher la synchro Supabase
      // à chaque rechargement local (évite les écrasements en cascade).
      final localAppointments = await _localDb.getAppointmentsForUser(
        _currentUser!.id,
        _currentUser!.role,
      );
      _appointments =
          localAppointments.map((a) => a.toAppointment()).toList();

      final localNotifications =
          await _localDb.getNotificationsForUser(_currentUser!.id);
      _notifications = localNotifications
          .map((n) => n.toAppNotification())
          .toList();
    } else {
      _appointments = [];
      _notifications = [];
    }

    notifyListeners();
  }

  /// Alias interne conservé pour la lisibilité.
  Future<void> _loadAllFromLocal() => refreshLocalData();

  Future<void> _checkOnlineStatus() async {
    try {
      final session = _supabase.client.auth.currentSession;
      _isOnline = session != null;
    } catch (_) {
      _isOnline = false;
    }
  }

  Future<void> _loadCurrentUserFromLocal() async {
    final userId = _localDb.getSetting<String>('current_user_id');
    if (userId != null) {
      final localUser = await _localDb.getUserById(userId);
      if (localUser != null) {
        _currentUser = localUser.toAppUser();
        notifyListeners();
      }
    }
  }

  Future<void> _syncWithSupabase() async {
    try {
      final user = await _supabase.getCurrentUser();
      if (user != null) {
        final profile = await _supabase.getProfile(user.id);
        if (profile != null) {
          _currentUser = AppUser(
            id: user.id,
            name: profile['name'] ?? user.email ?? '',
            email: user.email ?? '',
            password: '',
            role: profile['role'] == 'barber' ? UserRole.barber : UserRole.client,
            phone: profile['phone'],
            address: profile['address'],
            profileImage: profile['profile_image'],
            createdAt:
                DateTime.tryParse(profile['created_at'] ?? '') ?? DateTime.now(),
          );
          // Save to local
          await _saveUserToLocal(_currentUser!);
          notifyListeners();
        }
      }
    } catch (e) {
      _isOnline = false;
      debugPrint('Supabase sync failed: $e');
    }
  }

  Future<void> _saveUserToLocal(AppUser user) async {
    final localUser = LocalUser.fromAppUser(user, '');
    await _localDb.updateUser(localUser);
    await _localDb.setSetting('current_user_id', user.id);
  }

  // Authentification - OFFLINE FIRST
  Future<String?> login(String email, String password) async {
    // Try local first
    final localUser = await _localDb.getUserByEmail(email);
    if (localUser != null && await _localDb.verifyPassword(email, password)) {
      _currentUser = localUser.toAppUser();
      await _localDb.setSetting('current_user_id', localUser.id);

      // Charge les rendez-vous / notifications de cet utilisateur.
      await refreshLocalData();

      // Try to sync with Supabase in background
      if (_isOnline) {
        _syncWithSupabase();
      }
      return null;
    }

    // Fallback to Supabase if online
    if (_isOnline) {
      try {
        final response = await _supabase.signIn(email: email, password: password);
        final user = response.user;
        if (user != null) {
          final profile = await _supabase.getProfile(user.id);
          _currentUser = AppUser(
            id: user.id,
            name: profile?['name'] ?? user.email ?? '',
            email: user.email ?? '',
            password: '',
            role:
                profile?['role'] == 'barber' ? UserRole.barber : UserRole.client,
            phone: profile?['phone'],
            address: profile?['address'],
            profileImage: profile?['profile_image'],
            createdAt:
                DateTime.tryParse(profile?['created_at'] ?? '') ?? DateTime.now(),
          );
          await _saveUserToLocal(_currentUser!);
          await refreshLocalData();
          return null;
        }
      } catch (e) {
        return 'Email ou mot de passe incorrect';
      }
    }

    return 'Email ou mot de passe incorrect';
  }

  Future<String?> signInWithGoogle({required UserRole role}) async {
    if (!_isOnline) return 'Connexion Google nécessite une connexion internet';
    
    try {
      final error = await _supabase.signInWithGoogle(role: role);
      if (error != null) return error;

      final user = await _supabase.getCurrentUser();
      if (user == null) return 'Connexion Google échouée.';

      final profile = await _supabase.getProfile(user.id);
      _currentUser = AppUser(
        id: user.id,
        name: profile?['name'] ?? user.email ?? '',
        email: user.email ?? '',
        password: '',
        role: profile?['role'] == 'barber' ? UserRole.barber : UserRole.client,
        phone: profile?['phone'],
        address: profile?['address'],
        profileImage: profile?['profile_image'],
        createdAt:
            DateTime.tryParse(profile?['created_at'] ?? '') ?? DateTime.now(),
      );
      await _saveUserToLocal(_currentUser!);
      await refreshLocalData();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register(
    String name,
    String email,
    String phone,
    String password,
    UserRole role,
  ) async {
    // Check if user already exists locally
    final existingLocal = await _localDb.getUserByEmail(email);
    if (existingLocal != null) {
      return 'Un compte avec cet email existe déjà';
    }

    // Create user locally first (offline-first)
    final localUser = await _localDb.createUser(
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
    );

    _currentUser = localUser.toAppUser();
    await _localDb.setSetting('current_user_id', localUser.id);
    await refreshLocalData();

    // Try to sync with Supabase if online
    if (_isOnline) {
      try {
        final response = await _supabase.signUp(
          email: email,
          password: password,
          name: name,
          role: role == UserRole.barber ? 'barber' : 'client',
          phone: phone,
        );

        final user = response.user;
        if (user != null) {
          // Update local user with Supabase ID
          localUser.supabaseId = user.id;
          localUser.isSynced = true;
          await _localDb.updateUser(localUser);
          
          _currentUser = AppUser(
            id: user.id,
            name: name,
            email: email,
            password: '',
            role: role,
            phone: phone,
            createdAt: DateTime.now(),
          );
          await _saveUserToLocal(_currentUser!);
          await refreshLocalData();
        }
        return null;
      } catch (e) {
        final msg = e.toString();
        // User created locally, will sync later
        debugPrint('Supabase signup failed (will sync later): $e');
        
        if (msg.contains('over_email_send_rate_limit') ||
            msg.toLowerCase().contains('email rate exceeded')) {
          return "Compte créé localement. Synchronisation différée.";
        }
        return "Compte créé localement. $msg";
      }
    }

    return null; // Success locally
  }

  Future<void> logout() async {
    await _localDb.setSetting('current_user_id', null);
    if (_isOnline) {
      try {
        await _supabase.signOut();
      } catch (e) {
        debugPrint('SignOut ignoré: $e');
      }
    }
    _currentUser = null;
    _appointments = [];
    _notifications = [];
    notifyListeners();
  }

  // Gestion du profil
  Future<void> updateProfile(AppUser updatedUser) async {
    // Update locally first
    if (_currentUser != null) {
      final localUser = await _localDb.getUserById(_currentUser!.id);
      if (localUser != null) {
        localUser.name = updatedUser.name;
        localUser.phone = updatedUser.phone;
        localUser.address = updatedUser.address;
        localUser.profileImage = updatedUser.profileImage;
        await _localDb.updateUser(localUser);
      }
    }

    _currentUser = updatedUser;
    await _saveUserToLocal(updatedUser);
    notifyListeners();

    // Sync with Supabase if online
    if (_isOnline) {
      try {
        await _supabase.client.from('profiles').update({
          'name': updatedUser.name,
          'phone': updatedUser.phone,
          'address': updatedUser.address,
          'profile_image': updatedUser.profileImage,
        }).eq('id', updatedUser.id);
      } catch (e) {
        debugPrint('Profile sync failed: $e');
      }
    }
  }

  // Coiffures - OFFLINE FIRST
  Future<void> loadHaircutStyles(String barberId) async {
    // Load from local first
    final localStyles = await _localDb.getStylesForBarber(barberId);
    _haircutStyles = localStyles.map((s) => s.toHaircutStyle()).toList();
    notifyListeners();

    // Try to sync from Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.getStylesForBarber(barberId);
        final supabaseStyles = data
            .map((e) => HaircutStyle(
                  id: e['id'] ?? '',
                  barberId: e['barber_id'] ?? '',
                  name: e['name'] ?? '',
                  description: e['description'] ?? '',
                  price: (e['price'] ?? 0).toDouble(),
                  imageUrl: e['image_url'] ?? '',
                  isLocalPath: false,
                  createdAt:
                      DateTime.tryParse(e['created_at'] ?? '') ?? DateTime.now(),
                  supabaseId: e['id'],
                ))
            .toList();

        // Merge: match by supabaseId (for locally-created styles that were synced)
        // or by name + barberId (for styles that only exist on Supabase)
        for (final style in supabaseStyles) {
          final existing = _haircutStyles.indexWhere((s) =>
              s.supabaseId == style.id ||
              (s.barberId == style.barberId && s.name == style.name));
          if (existing >= 0) {
            // Preserve the local id and supabaseId, update the rest from Supabase
            _haircutStyles[existing] = style.copyWith(
              id: _haircutStyles[existing].id,
              supabaseId: _haircutStyles[existing].supabaseId ?? style.supabaseId,
            );
          } else {
            _haircutStyles.add(style);
          }
        }

        // Save to local, matching by supabaseId to avoid duplicates
        for (final style in supabaseStyles) {
          final allLocal = _localDb.getAllStyles();
          final existingLocal = LocalDatabaseService.findByOrNull(
            allLocal,
            (s) => s.supabaseId == style.id,
          );
          if (existingLocal != null) {
            existingLocal.isSynced = true;
            await _localDb.updateStyle(existingLocal);
          } else {
            final localStyle = LocalHaircutStyle.fromHaircutStyle(style);
            localStyle.isSynced = true;
            await _localDb.addStyle(localStyle);
          }
        }

        notifyListeners();
      } catch (e) {
        debugPrint('Styles sync failed: $e');
      }
    }
  }

  List<HaircutStyle> stylesForBarber(String barberId) {
    return _haircutStyles.where((s) => s.barberId == barberId).toList();
  }

  Future<void> addHaircutStyle(HaircutStyle style) async {
    // ID local unique pour ne jamais écraser une coiffure existante.
    final localId =
        'style_${DateTime.now().microsecondsSinceEpoch}_${_localIdCounter++}';
    final newStyle = style.copyWith(id: localId);

    // Save locally first
    final localStyle = LocalHaircutStyle.fromHaircutStyle(newStyle);
    await _localDb.addStyle(localStyle);
    _haircutStyles.add(newStyle);
    notifyListeners();

    // Sync with Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.addHaircutStyle(
          barberId: newStyle.barberId,
          name: newStyle.name,
          description: newStyle.description,
          price: newStyle.price,
          imageUrl: newStyle.imageUrl,
        );
        final remoteId = data['id'] as String?;
        if (remoteId == null || remoteId.isEmpty) {
          debugPrint('Style insert failed, style kept local-only');
          return;
        }

        // L'ID Supabase va dans `supabaseId`, l'ID local reste inchangé.
        localStyle.supabaseId = remoteId;
        localStyle.isSynced = true;
        await _localDb.updateStyle(localStyle);

        final index = _haircutStyles.indexWhere((s) => s.id == localId);
        if (index >= 0) {
          _haircutStyles[index] = newStyle.copyWith(supabaseId: remoteId);
        }
        notifyListeners();
      } catch (e) {
        debugPrint('Style sync failed: $e');
      }
    }
  }

  Future<void> updateHaircutStyle(HaircutStyle style) async {
    // Update locally
    final localStyle = LocalHaircutStyle.fromHaircutStyle(style);
    await _localDb.updateStyle(localStyle);

    final index = _haircutStyles.indexWhere((s) => s.id == style.id);
    if (index != -1) {
      _haircutStyles[index] = style;
      notifyListeners();
    }

    // Sync avec Supabase en utilisant l'UUID distant, pas l'ID local.
    final remoteId = style.supabaseId;
    if (_isOnline && remoteId != null && remoteId.isNotEmpty) {
      try {
        await _supabase.updateHaircutStyle(remoteId, {
          'name': style.name,
          'description': style.description,
          'price': style.price,
          'image_url': style.imageUrl,
        });
        localStyle.isSynced = true;
        await _localDb.updateStyle(localStyle);
      } catch (e) {
        debugPrint('Style update sync failed: $e');
      }
    }
  }

  Future<void> deleteHaircutStyle(String styleId) async {
    final index = _haircutStyles.indexWhere((s) => s.id == styleId);
    // L'ID Supabase est un UUID : l'ID local (style_1699999...) n'est pas
    // un identifiant valide pour la table distante.
    final remoteId = index >= 0 ? _haircutStyles[index].supabaseId : null;

    await _localDb.deleteStyle(styleId);
    _haircutStyles.removeWhere((s) => s.id == styleId);
    notifyListeners();

    if (_isOnline && remoteId != null && remoteId.isNotEmpty) {
      try {
        await _supabase.deleteHaircutStyle(remoteId);
      } catch (e) {
        debugPrint('Style delete sync failed: $e');
      }
    }
  }

  // Créneaux - OFFLINE FIRST
  Future<void> loadTimeSlots(String barberId) async {
    // Load from local first
    final localSlots = await _localDb.getSlotsForBarber(barberId);
    _timeSlots = localSlots.map((s) => s.toTimeSlot()).toList();
    notifyListeners();

    // Try to sync from Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.getAvailableSlotsForBarber(barberId);
        final supabaseSlots = data
            .map((e) => TimeSlot(
                  id: e['id'] ?? '',
                  barberId: e['barber_id'] ?? '',
                  dateTime:
                      DateTime.tryParse(e['date_time'] ?? '') ?? DateTime.now(),
                  isBooked: e['is_booked'] ?? false,
                  createdAt:
                      DateTime.tryParse(e['created_at'] ?? '') ?? DateTime.now(),
                  supabaseId: e['id'],
                ))
            .toList();

        // Merge: match by supabaseId (for locally-created slots that were synced)
        // or by dateTime + barberId (for slots that only exist on Supabase)
        for (final slot in supabaseSlots) {
          final existing = _timeSlots.indexWhere((s) =>
              s.supabaseId == slot.id ||
              (s.barberId == slot.barberId && s.dateTime == slot.dateTime));
          if (existing >= 0) {
            // Preserve the local id and supabaseId, update the rest from Supabase
            _timeSlots[existing] = slot.copyWith(
              id: _timeSlots[existing].id,
              supabaseId: _timeSlots[existing].supabaseId ?? slot.supabaseId,
            );
          } else {
            _timeSlots.add(slot);
          }
        }

        // Save Supabase slots to local DB, matching by supabaseId to avoid duplicates
        for (final slot in supabaseSlots) {
          final allLocal = _localDb.getAllSlots();
          final existingLocal = LocalDatabaseService.findByOrNull(
            allLocal,
            (s) => s.supabaseId == slot.id,
          );
          if (existingLocal != null) {
            existingLocal.isBooked = slot.isBooked;
            existingLocal.isSynced = true;
            await _localDb.updateSlot(existingLocal);
          } else {
            final localSlot = LocalTimeSlot.fromTimeSlot(slot);
            localSlot.isSynced = true;
            await _localDb.addSlot(localSlot);
          }
        }

        notifyListeners();
      } catch (e) {
        debugPrint('Slots sync failed: $e');
      }
    }
  }

  List<TimeSlot> availableSlotsForBarber(String barberId) {
    return _timeSlots
        .where((s) => s.barberId == barberId && !s.isBooked)
        .toList();
  }

  List<TimeSlot> get allAvailableSlots {
    return _timeSlots.where((s) => !s.isBooked).toList();
  }

  /// Ajoute un créneau SANS jamais écraser un créneau existant.
  /// - Refuse un doublon sur (barberId, dateTime) au lieu d'écraser l'ancien.
  /// - Conserve un `id` local unique : le créneau ajouté ne peut donc pas
  ///   remplacer une autre entrée dans la base locale ni en mémoire.
  Future<TimeSlot?> addTimeSlot(TimeSlot slot) async {
    final exists = _timeSlots.any((s) =>
        s.barberId == slot.barberId &&
        s.dateTime.year == slot.dateTime.year &&
        s.dateTime.month == slot.dateTime.month &&
        s.dateTime.day == slot.dateTime.day &&
        s.dateTime.hour == slot.dateTime.hour &&
        s.dateTime.minute == slot.dateTime.minute);
    if (exists) {
      debugPrint('Créneau déjà présent, ajout ignoré: ${slot.dateTime}');
      return null;
    }

    // ID local garanti unique (le timestamp seul peutcollisionner si deux
    // ajouts ont lieu dans la même milliseconde).
    final localId =
        'slot_${DateTime.now().microsecondsSinceEpoch}_${_localIdCounter++}';

    // Save locally first
    final localSlot = LocalTimeSlot.fromTimeSlot(
      slot.copyWith(id: localId, isBooked: false),
    );
    await _localDb.addSlot(localSlot);

    final newSlot = TimeSlot(
      id: localSlot.id,
      barberId: slot.barberId,
      dateTime: slot.dateTime,
      isBooked: false,
      createdAt: localSlot.createdAt,
      supabaseId: null,
    );
    _timeSlots.add(newSlot);
    notifyListeners();

    // Sync with Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.addTimeSlot(
          barberId: slot.barberId,
          dateTime: slot.dateTime,
        );
        // Insertion échouée : on garde le créneau en local, non synchronisé,
        // pour ne pas le marquer à tort comme synchronisé.
        final remoteId = data['id'] as String?;
        if (remoteId == null || remoteId.isEmpty) {
          debugPrint('Slot insert failed, slot kept local-only');
          return newSlot;
        }

        // On stocke l'ID Supabase dans `supabaseId` SANS changer l'ID local :
        // l'ID local reste stable et n'écrase jamais un autre créneau.
        localSlot.supabaseId = remoteId;
        localSlot.isSynced = true;
        await _localDb.updateSlot(localSlot);

        // Mise à jour en mémoire en ciblant l'ID local réellement inséré.
        final index = _timeSlots.indexWhere((s) => s.id == localId);
        if (index >= 0) {
          _timeSlots[index] = newSlot.copyWith(supabaseId: remoteId);
        }
        notifyListeners();
      } catch (e) {
        debugPrint('Slot sync failed: $e');
      }
    }

    return newSlot;
  }

  Future<void> deleteTimeSlot(String slotId) async {
    if (slotId.trim().isEmpty) return;
    final index = _timeSlots.indexWhere((s) => s.id == slotId);
    // Utilise l'ID Supabase (UUID) et non l'ID local, sinon Postgrest
    // rejette la requête et rien n'est jamais supprimé côté distant.
    final remoteId = index >= 0 ? _timeSlots[index].supabaseId : null;

    await _localDb.deleteSlot(slotId);
    _timeSlots.removeWhere((s) => s.id == slotId);
    notifyListeners();

    if (_isOnline && remoteId != null && remoteId.isNotEmpty) {
      try {
        await _supabase.deleteTimeSlot(remoteId);
      } catch (e) {
        debugPrint('Slot delete sync failed: $e');
      }
    }
  }

  // Rendez-vous - OFFLINE FIRST
  Future<String?> bookAppointment({
    required String styleId,
    required String slotId,
  }) async {
    if (_currentUser == null) return 'Vous devez être connecté';
    if (_currentUser!.role != UserRole.client)
      return 'Seuls les clients peuvent réserver';

    final style = _haircutStyles.firstWhere((s) => s.id == styleId);
    final slot = _timeSlots.firstWhere((s) => s.id == slotId);
    final barber = _users.firstWhere((u) => u.id == slot.barberId);

    if (slot.isBooked) return 'Ce créneau n\'est plus disponible';

    // Create appointment locally first
    final appointmentId =
        'appt_${DateTime.now().microsecondsSinceEpoch}_${_localIdCounter++}';
    final newAppointment = Appointment(
      id: appointmentId,
      clientId: _currentUser!.id,
      clientName: _currentUser!.name,
      barberId: barber.id,
      barberName: barber.name,
      slotId: slotId,
      dateTime: slot.dateTime,
      styleId: styleId,
      styleName: style.name,
      price: style.price,
      status: AppointmentStatus.pending,
      createdAt: DateTime.now(),
    );

    // Save locally
    final localAppointment = LocalAppointment.fromAppointment(newAppointment);
    await _localDb.addAppointment(localAppointment);
    
    // Update slot locally
    final localSlot = await _localDb.getSlotsForBarber(barber.id);
    final slotIndex = localSlot.indexWhere((s) => s.id == slotId);
    if (slotIndex >= 0) {
      localSlot[slotIndex].isBooked = true;
      await _localDb.updateSlot(localSlot[slotIndex]);
    }
    
    slot.isBooked = true;
    _appointments.add(newAppointment);
    notifyListeners();

    // Sync avec Supabase. Les colonnes distantes attendent des UUID :
    // on n'envoie les IDs distants que s'ils sont connus.
    final remoteSlotId = slot.supabaseId;
    final remoteStyleId = style.supabaseId;
    if (_isOnline && remoteSlotId != null && remoteStyleId != null) {
      try {
        final appointment = await _supabase.bookAppointment(
          clientId: _currentUser!.id,
          clientName: _currentUser!.name,
          barberId: barber.id,
          barberName: barber.name,
          slotId: remoteSlotId,
          dateTime: slot.dateTime,
          styleId: remoteStyleId,
          styleName: style.name,
          price: style.price,
        );

        final remoteId = appointment['id'] as String?;
        if (remoteId == null || remoteId.isEmpty) {
          debugPrint('Appointment insert failed, kept local-only');
          return null;
        }

        localAppointment.supabaseId = remoteId;
        localAppointment.isSynced = true;
        await _localDb.updateAppointment(localAppointment);

        final index = _appointments.indexWhere((a) => a.id == appointmentId);
        if (index >= 0) {
          _appointments[index] = newAppointment.copyWith(supabaseId: remoteId);
        }
        notifyListeners();
      } catch (e) {
        debugPrint('Appointment sync failed: $e');
      }
    }

    return null;
  }

  Future<void> loadAppointments() async {
    if (_currentUser == null) return;
    
    // Load from local first
    final localAppointments = await _localDb.getAppointmentsForUser(
      _currentUser!.id,
      _currentUser!.role
    );
    _appointments = localAppointments.map((a) => a.toAppointment()).toList();
    notifyListeners();

    // Try to sync from Supabase if online
    if (_isOnline) {
      try {
        final data = _currentUser!.role == UserRole.client
            ? await _supabase.getClientAppointments(_currentUser!.id)
            : await _supabase.getBarberAppointments(_currentUser!.id);

        final supabaseAppointments = data
            .map((e) => Appointment(
                  id: e['id'] ?? '',
                  clientId: e['client_id'] ?? '',
                  clientName: e['client_name'] ?? '',
                  barberId: e['barber_id'] ?? '',
                  barberName: e['barber_name'] ?? '',
                  slotId: e['slot_id'] ?? '',
                  dateTime:
                      DateTime.tryParse(e['date_time'] ?? '') ?? DateTime.now(),
                  styleId: e['style_id'] ?? '',
                  styleName: e['style_name'] ?? '',
                  price: (e['price'] ?? 0).toDouble(),
                  status: AppointmentStatus.values.firstWhere(
                    (s) => s.name == (e['status'] ?? 'pending'),
                    orElse: () => AppointmentStatus.pending,
                  ),
                  createdAt:
                      DateTime.tryParse(e['created_at'] ?? '') ?? DateTime.now(),
                  supabaseId: e['id'],
                  paymentMethod: PaymentMethod.cash,
                  isPaid: e['is_paid'] ?? false,
                  paidAt: DateTime.tryParse(e['paid_at'] ?? ''),
                ))
            .toList();

        for (final appt in supabaseAppointments) {
          final existing = _appointments.indexWhere((a) =>
              a.supabaseId == appt.id ||
              (a.clientId == appt.clientId &&
                  a.barberId == appt.barberId &&
                  a.dateTime == appt.dateTime));
          if (existing >= 0) {
            _appointments[existing] = appt.copyWith(
              id: _appointments[existing].id,
              supabaseId: _appointments[existing].supabaseId ?? appt.supabaseId,
            );
          } else {
            _appointments.add(appt);
          }
        }

        for (final appt in supabaseAppointments) {
          final allLocal = _localDb.getAllAppointments();
          final existingLocal = LocalDatabaseService.findByOrNull(
            allLocal,
            (a) => a.supabaseId == appt.id,
          );
          if (existingLocal != null) {
            existingLocal.isSynced = true;
            existingLocal.isPaid = appt.isPaid;
            existingLocal.paidAt = appt.paidAt;
            await _localDb.updateAppointment(existingLocal);
          } else {
            final localAppt = LocalAppointment.fromAppointment(appt);
            localAppt.isSynced = true;
            await _localDb.addAppointment(localAppt);
          }
        }
        
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading appointments: $e');
      }
    }
  }

  String _getStatusMessage(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.accepted:
        return 'Votre rendez-vous a été accepté';
      case AppointmentStatus.rejected:
        return 'Votre rendez-vous a été refusé';
      case AppointmentStatus.cancelled:
        return 'Le rendez-vous a été annulé';
      default:
        return '';
    }
  }

  List<Appointment> getClientAppointments() {
    if (_currentUser == null) return [];
    return _appointments.where((a) => a.clientId == _currentUser!.id).toList();
  }

  List<Appointment> getBarberAppointments() {
    if (_currentUser == null) return [];
    return _appointments.where((a) => a.barberId == _currentUser!.id).toList();
  }

  Future<void> updateAppointmentStatus(
      String appointmentId, AppointmentStatus status) async {
    final index = _appointments.indexWhere((a) => a.id == appointmentId);
    if (index != -1) {
      final target = _appointments[index];
      // L'ID distant est un UUID : on ne synchronise que si on le connaît.
      final remoteId = target.supabaseId;

      // Update locally first
      _appointments[index] = target.copyWith(status: status);

      final allLocalAppts = _localDb.getAllAppointments();
      final localIdx = allLocalAppts.indexWhere((a) => a.id == appointmentId);
      final localAppt = localIdx != -1 ? allLocalAppts[localIdx] : null;
      if (localAppt != null) {
        localAppt.status = status.name;
        await _localDb.updateAppointment(localAppt);
      }

      notifyListeners();

      // Create notification locally
      final notification = AppNotification(
        id: 'notif_${DateTime.now().microsecondsSinceEpoch}_${_localIdCounter++}',
        userId: target.clientId,
        title: 'Mise à jour rendez-vous',
        message: _getStatusMessage(status),
        type: NotificationType.appointment,
        appointmentId: appointmentId,
        isRead: false,
        createdAt: DateTime.now(),
      );
      final localNotif = LocalNotification.fromAppNotification(notification);
      await _localDb.addNotification(localNotif);
      if (target.clientId == _currentUser?.id) {
        _notifications.add(notification);
      }

      // Sync with Supabase if online
      if (_isOnline) {
        try {
          if (remoteId != null && remoteId.isNotEmpty) {
            await _supabase.updateAppointmentStatus(remoteId, status.name);
            if (localAppt != null) {
              localAppt.isSynced = true;
              await _localDb.updateAppointment(localAppt);
            }
          }

          await _supabase.addNotification(
            userId: target.clientId,
            title: 'Mise à jour rendez-vous',
            message: _getStatusMessage(status),
            type: 'validation',
            appointmentId: remoteId,
          );
        } catch (e) {
          debugPrint('Appointment status sync failed: $e');
        }
      }
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await updateAppointmentStatus(appointmentId, AppointmentStatus.cancelled);
  }

  /// Marque un rendez-vous comme réglé en espèces.
  /// Appelé par le coiffeur une fois la prestation terminée et l'argent reçu.
  Future<void> markAppointmentAsPaid(String appointmentId) async {
    final index = _appointments.indexWhere((a) => a.id == appointmentId);
    if (index == -1) return;

    final when = DateTime.now();
    _appointments[index].markAsPaid(when: when);

    final allLocal = _localDb.getAllAppointments();
    final localIdx = allLocal.indexWhere((a) => a.id == appointmentId);
    LocalAppointment? localAppt;
    if (localIdx != -1) {
      localAppt = allLocal[localIdx];
      localAppt.isPaid = true;
      localAppt.paidAt = when;
      await _localDb.updateAppointment(localAppt);
    }

    notifyListeners();

    // Synchronisation distante via l'UUID.
    final remoteId = _appointments[index].supabaseId;
    if (_isOnline && remoteId != null && remoteId.isNotEmpty) {
      try {
        await _supabase.client.from('appointments').update({
          'is_paid': true,
          'paid_at': when.toIso8601String(),
        }).eq('id', remoteId);
        if (localAppt != null) {
          localAppt.isSynced = true;
          await _localDb.updateAppointment(localAppt);
        }
      } catch (e) {
        debugPrint('Payment sync failed: $e');
      }
    }
  }

  // Statistiques pour coiffeur
  Future<Map<String, dynamic>> getBarberStats() async {
    if (_currentUser?.role != UserRole.barber) return {};

    final barberAppointments = getBarberAppointments();
    final now = DateTime.now();
    final thisMonth = barberAppointments
        .where((a) =>
            a.dateTime.year == now.year &&
            a.dateTime.month == now.month &&
            a.status == AppointmentStatus.accepted)
        .toList();

    final totalEarnings = thisMonth.fold(0.0, (sum, a) => sum + a.price);

    return {
      'totalAppointments': barberAppointments.length,
      'monthlyAppointments': thisMonth.length,
      'monthlyEarnings': totalEarnings,
      'pendingAppointments': barberAppointments
          .where((a) => a.status == AppointmentStatus.pending)
          .length,
    };
  }

  // Notifications - OFFLINE FIRST
  Future<void> loadNotifications() async {
    if (_currentUser == null) return;
    
    // Load from local first
    final localNotifications = await _localDb.getNotificationsForUser(_currentUser!.id);
    _notifications = localNotifications.map((n) => n.toAppNotification()).toList();
    notifyListeners();

    // Try to sync from Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.getNotifications(_currentUser!.id);
        final supabaseNotifications = data
            .map((e) => AppNotification(
                  id: e['id'] ?? '',
                  userId: e['user_id'] ?? '',
                  title: e['title'] ?? '',
                  message: e['message'] ?? '',
                  type: NotificationType.values.firstWhere(
                    (t) => t.name == (e['type'] ?? 'appointment'),
                    orElse: () => NotificationType.appointment,
                  ),
                  appointmentId: e['appointment_id'],
                  isRead: e['is_read'] ?? false,
                  createdAt:
                      DateTime.tryParse(e['created_at'] ?? '') ?? DateTime.now(),
                  supabaseId: e['id'],
                ))
            .toList();
        
        for (final notif in supabaseNotifications) {
          final existing = _notifications.indexWhere((n) =>
              n.supabaseId == notif.id ||
              (n.userId == notif.userId &&
                  n.title == notif.title &&
                  n.createdAt == notif.createdAt));
          if (existing >= 0) {
            _notifications[existing] = notif.copyWith(
              id: _notifications[existing].id,
              supabaseId: _notifications[existing].supabaseId ?? notif.supabaseId,
            );
          } else {
            _notifications.add(notif);
          }
        }

        for (final notif in supabaseNotifications) {
          final allLocal = _localDb.getAllNotifications();
          final existingLocal = LocalDatabaseService.findByOrNull(
            allLocal,
            (n) => n.supabaseId == notif.id,
          );
          if (existingLocal != null) {
            existingLocal.isSynced = true;
            await _localDb.updateNotification(existingLocal);
          } else {
            final localNotif = LocalNotification.fromAppNotification(notif);
            localNotif.isSynced = true;
            await _localDb.addNotification(localNotif);
          }
        }
        
        notifyListeners();
      } catch (e) {
        debugPrint('Notifications sync failed: $e');
      }
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    // Update locally first
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    String? remoteId;
    if (index != -1) {
      remoteId = _notifications[index].supabaseId;
      _notifications[index] = _notifications[index].copyWith(isRead: true);

      final allLocal = _localDb.getAllNotifications();
      final i = allLocal.indexWhere((n) => n.id == notificationId);
      if (i != -1) {
        allLocal[i].isRead = true;
        await _localDb.updateNotification(allLocal[i]);
      }

      notifyListeners();
    }

    // Sync avec Supabase via l'UUID distant.
    if (_isOnline && remoteId != null && remoteId.isNotEmpty) {
      try {
        await _supabase.markNotificationAsRead(remoteId);
      } catch (e) {
        debugPrint('Notification read sync failed: $e');
      }
    }
  }

  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? appointmentId,
  }) async {
    // Add locally first
    final notification = AppNotification(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}_${_localIdCounter++}',
      userId: userId,
      title: title,
      message: message,
      type: type,
      appointmentId: appointmentId,
      isRead: false,
      createdAt: DateTime.now(),
    );

    final localNotif = LocalNotification.fromAppNotification(notification);
    await _localDb.addNotification(localNotif);

    if (userId == _currentUser?.id) {
      _notifications.add(notification);
      notifyListeners();
    }

    // Sync with Supabase if online
    if (_isOnline) {
      try {
        final data = await _supabase.addNotification(
          userId: userId,
          title: title,
          message: message,
          type: type.name,
          appointmentId: appointmentId,
        );
        final remoteId = data['id'] as String?;
        if (remoteId != null && remoteId.isNotEmpty) {
          localNotif.supabaseId = remoteId;
          localNotif.isSynced = true;
          await _localDb.updateNotification(localNotif);

          final i = _notifications.indexWhere((n) => n.id == notification.id);
          if (i != -1) {
            _notifications[i] = notification.copyWith(supabaseId: remoteId);
          }
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Notification add sync failed: $e');
      }
    }
  }

  int get unreadNotificationsCount {
    return notifications.where((n) => !n.isRead).length;
  }
}
