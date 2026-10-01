import 'package:flutter/material.dart';
import 'dart:io';

// Énumérations
enum UserRole { client, barber }
enum AppointmentStatus { pending, accepted, rejected, cancelled }
enum NotificationType { appointment, validation, cancellation }

// Moyen de paiement.
// Aucune API de paiement mobile n'est encore disponible : la réservation se
// fait sans paiement et le règlement se fait en espèces à la fin de la prestation.
enum PaymentMethod { cash }

extension PaymentMethodLabel on PaymentMethod {
  String get label => 'Espèces';

  IconData get icon => Icons.payments_outlined;
}

// Palette de l'application : vert et blanc.
const Color kPrimaryColor = Color(0xFF14532D);
const Color kBgColor = Color(0xFFF4F7F4);
const Color kCardColor = Color(0xFFFFFFFF);

// Texte
const Color kTextPrimaryColor = Color(0xFF14261A);
const Color kTextSecondaryColor = Color(0xFF5C6F62);
const Color kTextMutedColor = Color(0xFF98A69C);

// Bordures et séparateurs
const Color kBorderColor = Color(0xFFE1E9E2);

// Ombres portées des cartes blanches
const Color kShadowColor = Color(0x14145A32);

// Modèle Utilisateur
class AppUser {
  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String? phone;
  final String? address;
  final String? profileImage;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.address,
    this.profileImage,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    UserRole? role,
    String? phone,
    String? address,
    String? profileImage,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// Modèle Coiffure
class HaircutStyle {
  final String id;
  final String barberId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isLocalPath;
  final DateTime createdAt;
  final String? supabaseId;

  HaircutStyle({
    required this.id,
    required this.barberId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isLocalPath = false,
    DateTime? createdAt,
    this.supabaseId,
  }) : createdAt = createdAt ?? DateTime.now();

  HaircutStyle copyWith({
    String? id,
    String? barberId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isLocalPath,
    DateTime? createdAt,
    String? supabaseId,
  }) {
    return HaircutStyle(
      id: id ?? this.id,
      barberId: barberId ?? this.barberId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isLocalPath: isLocalPath ?? this.isLocalPath,
      createdAt: createdAt ?? this.createdAt,
      supabaseId: supabaseId ?? this.supabaseId,
    );
  }
}

// Modèle Créneau
class TimeSlot {
  final String id;
  final String barberId;
  final DateTime dateTime;
  bool isBooked;
  final DateTime createdAt;
  final String? supabaseId;

  TimeSlot({
    required this.id,
    required this.barberId,
    required this.dateTime,
    this.isBooked = false,
    DateTime? createdAt,
    this.supabaseId,
  }) : createdAt = createdAt ?? DateTime.now();

  TimeSlot copyWith({
    String? id,
    String? barberId,
    DateTime? dateTime,
    bool? isBooked,
    DateTime? createdAt,
    String? supabaseId,
  }) {
    return TimeSlot(
      id: id ?? this.id,
      barberId: barberId ?? this.barberId,
      dateTime: dateTime ?? this.dateTime,
      isBooked: isBooked ?? this.isBooked,
      createdAt: createdAt ?? this.createdAt,
      supabaseId: supabaseId ?? this.supabaseId,
    );
  }
}

// Modèle Rendez-vous
class Appointment {
  final String id;
  final String clientId;
  final String clientName;
  final String barberId;
  final String barberName;
  final String slotId;
  final DateTime dateTime;
  final String styleId;
  final String styleName;
  final double price;
  AppointmentStatus status;
  final DateTime createdAt;
  final String? supabaseId;
  /// Moyen de paiement prévu. Seul `cash` est géré pour l'instant :
  /// le client réserve sans payer et règle en espèces après la prestation.
  final PaymentMethod paymentMethod;
  /// Passé à `true` par le coiffeur une fois le règlement en espèces encaissé.
  bool isPaid;
  DateTime? paidAt;

  Appointment({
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
    this.status = AppointmentStatus.pending,
    DateTime? createdAt,
    this.supabaseId,
    this.paymentMethod = PaymentMethod.cash,
    this.isPaid = false,
    this.paidAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Appointment copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? barberId,
    String? barberName,
    String? slotId,
    DateTime? dateTime,
    String? styleId,
    String? styleName,
    double? price,
    AppointmentStatus? status,
    DateTime? createdAt,
    String? supabaseId,
    PaymentMethod? paymentMethod,
    bool? isPaid,
    DateTime? paidAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      barberId: barberId ?? this.barberId,
      barberName: barberName ?? this.barberName,
      slotId: slotId ?? this.slotId,
      dateTime: dateTime ?? this.dateTime,
      styleId: styleId ?? this.styleId,
      styleName: styleName ?? this.styleName,
      price: price ?? this.price,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      supabaseId: supabaseId ?? this.supabaseId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  /// Règlement en espèces encaissé par le coiffeur.
  Appointment markAsPaid({DateTime? when}) {
    isPaid = true;
    paidAt = when ?? DateTime.now();
    return this;
  }
}

// Modèle Notification
class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final String? appointmentId;
  bool isRead;
  final DateTime createdAt;
  final String? supabaseId;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.appointmentId,
    this.isRead = false,
    DateTime? createdAt,
    this.supabaseId,
  }) : createdAt = createdAt ?? DateTime.now();

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    NotificationType? type,
    String? appointmentId,
    bool? isRead,
    DateTime? createdAt,
    String? supabaseId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      appointmentId: appointmentId ?? this.appointmentId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      supabaseId: supabaseId ?? this.supabaseId,
    );
  }
}

// Widget pour afficher les images
class StyleImage extends StatelessWidget {
  final String imageUrl;
  final bool isLocalPath;
  
  const StyleImage({
    super.key,
    required this.imageUrl,
    this.isLocalPath = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLocalPath && imageUrl.isNotEmpty) {
      return Image.file(
        File(imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    } else if (!isLocalPath && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    } else {
      return _buildPlaceholder();
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      color: kCardColor,
      child: const Center(
        child: Icon(
          Icons.photo_library_outlined,
          color: Colors.white38,
          size: 48,
        ),
      ),
    );
  }
}