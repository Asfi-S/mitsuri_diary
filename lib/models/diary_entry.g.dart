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

      // 🛠 якщо запис старий і tags = null → буде []
      tags: (fields.length > 4 && fields[4] != null)
          ? (fields[4] as List).cast<String>()
          : <String>[],

      // 🛠 якщо mood немає → default = 3
      mood: (fields.length > 5 && fields[5] != null)
          ? fields[5] as int
          : 3,
    );
  }

  @override
  void write(BinaryWriter writer, DiaryEntry obj) {
    writer
      ..writeByte(6)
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
      ..write(obj.mood);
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
