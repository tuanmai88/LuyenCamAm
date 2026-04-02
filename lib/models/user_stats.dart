import 'package:hive/hive.dart';

part 'user_stats.g.dart';

@HiveType(typeId: 0)
class UserStats extends HiveObject {
  @HiveField(0)
  int totalAttempts;

  @HiveField(1)
  int correctAttempts;

  @HiveField(2)
  int currentStreak;

  @HiveField(3)
  int bestStreak;

  @HiveField(4)
  int sessionCount;

  @HiveField(5)
  List<bool> recentHistory; // last 20 results

  @HiveField(6)
  int listenModeAttempts;

  @HiveField(7)
  int listenModeCorrect;

  @HiveField(8)
  int readModeAttempts;

  @HiveField(9)
  int readModeCorrect;

  @HiveField(10)
  Map<int, int> noteHitCount;   // midiNumber -> correct hits

  @HiveField(11)
  Map<int, int> noteMissCount;  // midiNumber -> misses

  @HiveField(12)
  DateTime lastPlayedAt;

  @HiveField(13)
  int totalDaysPlayed;

  UserStats({
    this.totalAttempts = 0,
    this.correctAttempts = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.sessionCount = 0,
    List<bool>? recentHistory,
    this.listenModeAttempts = 0,
    this.listenModeCorrect = 0,
    this.readModeAttempts = 0,
    this.readModeCorrect = 0,
    Map<int, int>? noteHitCount,
    Map<int, int>? noteMissCount,
    DateTime? lastPlayedAt,
    this.totalDaysPlayed = 0,
  })  : recentHistory = recentHistory ?? [],
        noteHitCount = noteHitCount ?? {},
        noteMissCount = noteMissCount ?? {},
        lastPlayedAt = lastPlayedAt ?? DateTime.now();

  double get overallAccuracy =>
      totalAttempts > 0 ? (correctAttempts / totalAttempts) * 100 : 0.0;

  double get recentAccuracy {
    if (recentHistory.isEmpty) return 0.0;
    final recent = recentHistory.length > 10
        ? recentHistory.sublist(recentHistory.length - 10)
        : recentHistory;
    return (recent.where((x) => x).length / recent.length) * 100;
  }

  DifficultyLevel get computedLevel {
    if (sessionCount >= 50 && overallAccuracy >= 80) return DifficultyLevel.master;
    if (sessionCount >= 25 && overallAccuracy >= 70) return DifficultyLevel.advanced;
    if (sessionCount >= 10 && overallAccuracy >= 60) return DifficultyLevel.intermediate;
    if (sessionCount >= 5) return DifficultyLevel.developing;
    return DifficultyLevel.beginner;
  }

  void recordAttempt({
    required bool correct,
    required bool isListenMode,
    required List<int> notesMidi,
  }) {
    totalAttempts++;
    if (correct) {
      correctAttempts++;
      currentStreak++;
      if (currentStreak > bestStreak) bestStreak = currentStreak;
    } else {
      currentStreak = 0;
    }

    sessionCount++;
    recentHistory.add(correct);
    if (recentHistory.length > 20) recentHistory.removeAt(0);

    if (isListenMode) {
      listenModeAttempts++;
      if (correct) listenModeCorrect++;
    } else {
      readModeAttempts++;
      if (correct) readModeCorrect++;
    }

    // Track per-note performance
    for (final midi in notesMidi) {
      if (correct) {
        noteHitCount[midi] = (noteHitCount[midi] ?? 0) + 1;
      } else {
        noteMissCount[midi] = (noteMissCount[midi] ?? 0) + 1;
      }
    }

    lastPlayedAt = DateTime.now();
  }

  // Notes the user struggles with most
  List<int> get weakestNotes {
    final scores = <int, double>{};
    final allMidis = {...noteHitCount.keys, ...noteMissCount.keys};
    for (final midi in allMidis) {
      final hits = noteHitCount[midi] ?? 0;
      final misses = noteMissCount[midi] ?? 0;
      final total = hits + misses;
      if (total > 0) scores[midi] = misses / total;
    }
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).map((e) => e.key).toList();
  }
}

// Local enum to avoid circular import
enum DifficultyLevel {
  beginner, developing, intermediate, advanced, master
}
