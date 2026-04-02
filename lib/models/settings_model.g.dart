// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 1;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      maxNotes: fields[0] as int,
      aiMode: fields[1] as String,
      tempo: fields[2] as String,
      showNoteNames: fields[3] as bool,
      includeBlackKeys: fields[4] as bool,
      enabled: fields[5] as bool,
      randomMode: fields[6] as bool,
      volume: fields[7] as double,
      hapticFeedback: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.maxNotes)
      ..writeByte(1)
      ..write(obj.aiMode)
      ..writeByte(2)
      ..write(obj.tempo)
      ..writeByte(3)
      ..write(obj.showNoteNames)
      ..writeByte(4)
      ..write(obj.includeBlackKeys)
      ..writeByte(5)
      ..write(obj.enabled)
      ..writeByte(6)
      ..write(obj.randomMode)
      ..writeByte(7)
      ..write(obj.volume)
      ..writeByte(8)
      ..write(obj.hapticFeedback);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
