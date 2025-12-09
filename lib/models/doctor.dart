import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

class Doctor {
  String id;
  String name;
  String specialty;
  String address;
  String? timeFrom; // stored as "HH:mm"
  String? timeTo; // stored as "HH:mm"
  List<String> days; // e.g. ["Mon", "Tue"] or ["Lun", "Mar"]
  String? phone;
  String? email;
  String? notes;
  String? medications;
  bool isPriority;

  Doctor({
    String? id,
    required this.name,
    required this.specialty,
    required this.address,
    this.timeFrom,
    this.timeTo,
    this.days = const [],
    this.phone,
    this.email,
    this.notes,
    this.medications,
    this.isPriority = false,
  }) : id = id ?? const Uuid().v4();
}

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
      id: fields[0] as String?,
      name: fields[1] as String,
      specialty: fields[2] as String,
      address: fields[3] as String,
      timeFrom: fields[4] as String?,
      timeTo: fields[5] as String?,
      days: (fields[6] as List).cast<String>(),
      phone: fields[7] as String?,
      email: fields[8] as String?,
      notes: fields[9] as String?,
      medications: fields[10] as String?,
      isPriority: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Doctor obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.specialty)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.timeFrom)
      ..writeByte(5)
      ..write(obj.timeTo)
      ..writeByte(6)
      ..write(obj.days)
      ..writeByte(7)
      ..write(obj.phone)
      ..writeByte(8)
      ..write(obj.email)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.medications)
      ..writeByte(11)
      ..write(obj.isPriority);
  }
}
