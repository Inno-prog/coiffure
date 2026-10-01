import 'package:hive/hive.dart';
import 'models.dart';

part 'local_models.g.dart';

@HiveType(typeId: 0)
class LocalUser extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String passwordHash;

  @HiveField(4)
  String role;

  @HiveField(5)
  String? phone;

  @HiveField(6)
  String? address;

  @HiveField(7)
  String? profileImage;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String? supabaseId;

  LocalUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
    this.phone,
    this.address,
    this.profileImage,
    required this.createdAt,
    this.isSynced = false,
    this.supabaseId,
  });

  AppUser toAppUser() {
    return AppUser(
      id: id,
      name: name,
      email: email,
      password: '',
      role: role == 'barber' ? UserRole.barber : UserRole.client,
      phone: phone,
      address: address,
      profileImage: profileImage,
      createdAt: createdAt,
    );
  }

  factory LocalUser.fromAppUser(AppUser user, String passwordHash) {
    return LocalUser(
      id: user.id,
      name: user.name,
      email: user.email,
      passwordHash: passwordHash,
      role: user.role == UserRole.barber ? 'barber' : 'client',
      phone: user.phone,
      address: user.address,
      profileImage: user.profileImage,
      createdAt: user.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'role': role,
      'phone': phone,
      'address': address,
      'profile_image': profileImage,
      'created_at': createdAt.toIso8601String(),
      'is_synced': isSynced,
      'supabase_id': supabaseId,
    };
  }
}

@HiveType(typeId: 1)
class LocalHaircutStyle extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String barberId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String description;

  @HiveField(4)
  double price;

  @HiveField(5)
  String imageUrl;

  @HiveField(6)
  bool isLocalPath;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool isSynced;

  @HiveField(9)
  String? supabaseId;

  LocalHaircutStyle({
    required this.id,
    required this.barberId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isLocalPath,
    required this.createdAt,
    this.isSynced = false,
    this.supabaseId,
  });

  HaircutStyle toHaircutStyle() {
    return HaircutStyle(
      id: id,
      barberId: barberId,
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      isLocalPath: isLocalPath,
      createdAt: createdAt,
      supabaseId: supabaseId,
    );
  }

  factory LocalHaircutStyle.fromHaircutStyle(HaircutStyle style) {
    return LocalHaircutStyle(
      id: style.id,
      barberId: style.barberId,
      name: style.name,
      description: style.description,
      price: style.price,
      imageUrl: style.imageUrl,
      isLocalPath: style.isLocalPath,
      createdAt: style.createdAt,
      supabaseId: style.supabaseId,
    );
  }
}

@HiveType(typeId: 2)
class LocalTimeSlot extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String barberId;

  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  bool isBooked;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  bool isSynced;

  @HiveField(6)
  String? supabaseId;

  LocalTimeSlot({
    required this.id,
    required this.barberId,
    required this.dateTime,
    required this.isBooked,
    required this.createdAt,
    this.isSynced = false,
    this.supabaseId,
  });

  TimeSlot toTimeSlot() {
    return TimeSlot(
      id: id,
      barberId: barberId,
      dateTime: dateTime,
      isBooked: isBooked,
      createdAt: createdAt,
      supabaseId: supabaseId,
    );
  }

  factory LocalTimeSlot.fromTimeSlot(TimeSlot slot) {
    return LocalTimeSlot(
      id: slot.id,
      barberId: slot.barberId,
      dateTime: slot.dateTime,
      isBooked: slot.isBooked,
      createdAt: slot.createdAt,
      supabaseId: slot.supabaseId,
    );
  }
}

@HiveType(typeId: 3)
class LocalAppointment extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String clientId;

  @HiveField(2)
  String clientName;

  @HiveField(3)
  String barberId;

  @HiveField(4)
  String barberName;

  @HiveField(5)
  String slotId;

  @HiveField(6)
  DateTime dateTime;

  @HiveField(7)
  String styleId;

  @HiveField(8)
  String styleName;

  @HiveField(9)
  double price;

  @HiveField(10)
  String status;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  bool isSynced;

  @HiveField(13)
  String? supabaseId;

  /// Nom du moyen de paiement ('cash'). Stocké en String pour ne pas dépendre
  /// d'une valeur d'énumération dans Hive.
  @HiveField(14, defaultValue: 'cash')
  String paymentMethod;

  @HiveField(15, defaultValue: false)
  bool isPaid;

  @HiveField(16)
  DateTime? paidAt;

  LocalAppointment({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.barberId,
    required this.barberName,
    required this.slotId,
    required this.dateTime,
    required this.styleId,
    required this.styleName,
    required this.price,
    required this.status,
    required this.createdAt,
    this.isSynced = false,
    this.supabaseId,
    this.paymentMethod = 'cash',
    this.isPaid = false,
    this.paidAt,
  });

  Appointment toAppointment() {
    return Appointment(
      id: id,
      clientId: clientId,
      clientName: clientName,
      barberId: barberId,
      barberName: barberName,
      slotId: slotId,
      dateTime: dateTime,
      styleId: styleId,
      styleName: styleName,
      price: price,
      status: AppointmentStatus.values.firstWhere(
        (s) => s.name == status,
        orElse: () => AppointmentStatus.pending,
      ),
      createdAt: createdAt,
      supabaseId: supabaseId,
      paymentMethod: PaymentMethod.values.firstWhere(
        (p) => p.name == paymentMethod,
        orElse: () => PaymentMethod.cash,
      ),
      isPaid: isPaid,
      paidAt: paidAt,
    );
  }

  factory LocalAppointment.fromAppointment(Appointment appt) {
    return LocalAppointment(
      id: appt.id,
      clientId: appt.clientId,
      clientName: appt.clientName,
      barberId: appt.barberId,
      barberName: appt.barberName,
      slotId: appt.slotId,
      dateTime: appt.dateTime,
      styleId: appt.styleId,
      styleName: appt.styleName,
      price: appt.price,
      status: appt.status.name,
      createdAt: appt.createdAt,
      supabaseId: appt.supabaseId,
      paymentMethod: appt.paymentMethod.name,
      isPaid: appt.isPaid,
      paidAt: appt.paidAt,
    );
  }
}

@HiveType(typeId: 4)
class LocalNotification extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String title;

  @HiveField(3)
  String message;

  @HiveField(4)
  String type;

  @HiveField(5)
  String? appointmentId;

  @HiveField(6)
  bool isRead;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool isSynced;

  @HiveField(9)
  String? supabaseId;

  LocalNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.appointmentId,
    required this.isRead,
    required this.createdAt,
    this.isSynced = false,
    this.supabaseId,
  });

  AppNotification toAppNotification() {
    return AppNotification(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: NotificationType.values.firstWhere(
        (t) => t.name == type,
        orElse: () => NotificationType.appointment,
      ),
      appointmentId: appointmentId,
      isRead: isRead,
      createdAt: createdAt,
      supabaseId: supabaseId,
    );
  }

  factory LocalNotification.fromAppNotification(AppNotification notif) {
    return LocalNotification(
      id: notif.id,
      userId: notif.userId,
      title: notif.title,
      message: notif.message,
      type: notif.type.name,
      appointmentId: notif.appointmentId,
      isRead: notif.isRead,
      createdAt: notif.createdAt,
      supabaseId: notif.supabaseId,
    );
  }
}