// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserStatsAdapter extends TypeAdapter<UserStats> {
  @override
  final int typeId = 0;

  @override
  UserStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserStats(
      totalAttempts: fields[0] as int,
      correctAttempts: fields[1] as int,
      currentStreak: fields[2] as int,
      bestStreak: fields[3] as int,
      sessionCount: fields[4] as int,
      recentHistory: (fields[5] as List).cast<bool>(),
      listenModeAttempts: fields[6] as int,
      listenModeCorrect: fields[7] as int,
      readModeAttempts: fields[8] as int,
      readModeCorrect: fields[9] as int,
      noteHitCount: (fields[10] as Map).cast<int, int>(),
      noteMissCount: (fields[11] as Map).cast<int, int>(),
      lastPlayedAt: fields[12] as DateTime,
      totalDaysPlayed: fields[13] as int,
    );
  }

  @override
  void write(BinaryWriter writer, UserStats obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.totalAttempts)
      ..writeByte(1)
      ..write(obj.correctAttempts)
      ..writeByte(2)
      ..write(obj.currentStreak)
      ..writeByte(3)
      ..write(obj.bestStreak)
      ..writeByte(4)
      ..write(obj.sessionCount)
      ..writeByte(5)
      ..write(obj.recentHistory)
      ..writeByte(6)
      ..write(obj.listenModeAttempts)
      ..writeByte(7)
      ..write(obj.listenModeCorrect)
      ..writeByte(8)
      ..write(obj.readModeAttempts)
      ..writeByte(9)
      ..write(obj.readModeCorrect)
      ..writeByte(10)
      ..write(obj.noteHitCount)
      ..writeByte(11)
      ..write(obj.noteMissCount)
      ..writeByte(12)
      ..write(obj.lastPlayedAt)
      ..writeByte(13)
      ..write(obj.totalDaysPlayed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
