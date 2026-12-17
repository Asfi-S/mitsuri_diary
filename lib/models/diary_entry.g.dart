// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DiaryEntryAdapter extends TypeAdapter<DiaryEntry> {
  @override
  final int typeId = 1;

  @override
  DiaryEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiaryEntry(
      luminId: fields[0] as String,
      chronicleText: fields[1] as String,
      bornAt: fields[2] as DateTime,
      tunedAt: fields[3] as DateTime,
      tags: (fields[4] as List?)?.cast<String>() ?? [],
      mood: fields[5] as int? ?? 3,
      isPinned: fields[6] as bool? ?? false,
      remindAt: fields[7] as DateTime?,
      deletedAt: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, DiaryEntry obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.luminId)
      ..writeByte(1)
      ..write(obj.chronicleText)
      ..writeByte(2)
      ..write(obj.bornAt)
      ..writeByte(3)
      ..write(obj.tunedAt)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.mood)
      ..writeByte(6)
      ..write(obj.isPinned)
      ..writeByte(7)
      ..write(obj.remindAt)
      ..writeByte(8)
      ..write(obj.deletedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiaryEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
