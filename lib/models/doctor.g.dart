// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DoctorAdapter extends TypeAdapter<Doctor> {
  @override
  final int typeId = 0;

  @override
  Doctor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Doctor(
      id: fields[0] as String,
      name: fields[1] as String,
      specialty: fields[2] as String,
      location: fields[3] as String,
      rating: fields[4] as double,
      isAvailable: fields[5] as bool,
      imageUrl: fields[6] as String,
      about: fields[7] as String,
      availableDays: (fields[8] as List).cast<String>(),
      availableTimeSlots: (fields[9] as List).cast<String>(),
      experience: fields[10] as String,
      patientsServed: fields[11] as int,
      consultationFee: fields[12] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Doctor obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.specialty)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.rating)
      ..writeByte(5)
      ..write(obj.isAvailable)
      ..writeByte(6)
      ..write(obj.imageUrl)
      ..writeByte(7)
      ..write(obj.about)
      ..writeByte(8)
      ..write(obj.availableDays)
      ..writeByte(9)
      ..write(obj.availableTimeSlots)
      ..writeByte(10)
      ..write(obj.experience)
      ..writeByte(11)
      ..write(obj.patientsServed)
      ..writeByte(12)
      ..write(obj.consultationFee);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoctorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
