// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LocalUserAdapter extends TypeAdapter<LocalUser> {
  @override
  final int typeId = 0;

  @override
  LocalUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalUser(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      passwordHash: fields[3] as String,
      role: fields[4] as String,
      phone: fields[5] as String?,
      address: fields[6] as String?,
      profileImage: fields[7] as String?,
      createdAt: fields[8] as DateTime,
      isSynced: fields[9] as bool,
      supabaseId: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalUser obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.passwordHash)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.phone)
      ..writeByte(6)
      ..write(obj.address)
      ..writeByte(7)
      ..write(obj.profileImage)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.isSynced)
      ..writeByte(10)
      ..write(obj.supabaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalHaircutStyleAdapter extends TypeAdapter<LocalHaircutStyle> {
  @override
  final int typeId = 1;

  @override
  LocalHaircutStyle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalHaircutStyle(
      id: fields[0] as String,
      barberId: fields[1] as String,
      name: fields[2] as String,
      description: fields[3] as String,
      price: fields[4] as double,
      imageUrl: fields[5] as String,
      isLocalPath: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      isSynced: fields[8] as bool,
      supabaseId: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalHaircutStyle obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.barberId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.isLocalPath)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.isSynced)
      ..writeByte(9)
      ..write(obj.supabaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalHaircutStyleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalTimeSlotAdapter extends TypeAdapter<LocalTimeSlot> {
  @override
  final int typeId = 2;

  @override
  LocalTimeSlot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalTimeSlot(
      id: fields[0] as String,
      barberId: fields[1] as String,
      dateTime: fields[2] as DateTime,
      isBooked: fields[3] as bool,
      createdAt: fields[4] as DateTime,
      isSynced: fields[5] as bool,
      supabaseId: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalTimeSlot obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.barberId)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.isBooked)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.isSynced)
      ..writeByte(6)
      ..write(obj.supabaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalTimeSlotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalAppointmentAdapter extends TypeAdapter<LocalAppointment> {
  @override
  final int typeId = 3;

  @override
  LocalAppointment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalAppointment(
      id: fields[0] as String,
      clientId: fields[1] as String,
      clientName: fields[2] as String,
      barberId: fields[3] as String,
      barberName: fields[4] as String,
      slotId: fields[5] as String,
      dateTime: fields[6] as DateTime,
      styleId: fields[7] as String,
      styleName: fields[8] as String,
      price: fields[9] as double,
      status: fields[10] as String,
      createdAt: fields[11] as DateTime,
      isSynced: (fields[12] as bool?) ?? false,
      supabaseId: fields[13] as String?,
      paymentMethod: (fields[14] as String?) ?? 'cash',
      isPaid: (fields[15] as bool?) ?? false,
      paidAt: fields[16] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalAppointment obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.clientId)
      ..writeByte(2)
      ..write(obj.clientName)
      ..writeByte(3)
      ..write(obj.barberId)
      ..writeByte(4)
      ..write(obj.barberName)
      ..writeByte(5)
      ..write(obj.slotId)
      ..writeByte(6)
      ..write(obj.dateTime)
      ..writeByte(7)
      ..write(obj.styleId)
      ..writeByte(8)
      ..write(obj.styleName)
      ..writeByte(9)
      ..write(obj.price)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.isSynced)
      ..writeByte(13)
      ..write(obj.supabaseId)
      ..writeByte(14)
      ..write(obj.paymentMethod)
      ..writeByte(15)
      ..write(obj.isPaid)
      ..writeByte(16)
      ..write(obj.paidAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalAppointmentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalNotificationAdapter extends TypeAdapter<LocalNotification> {
  @override
  final int typeId = 4;

  @override
  LocalNotification read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalNotification(
      id: fields[0] as String,
      userId: fields[1] as String,
      title: fields[2] as String,
      message: fields[3] as String,
      type: fields[4] as String,
      appointmentId: fields[5] as String?,
      isRead: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      isSynced: fields[8] as bool,
      supabaseId: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalNotification obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.message)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.appointmentId)
      ..writeByte(6)
      ..write(obj.isRead)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.isSynced)
      ..writeByte(9)
      ..write(obj.supabaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalNotificationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
