import 'dart:math';
import '../models/note_model.dart';
import '../models/user_stats.dart';
import '../models/settings_model.dart';

/// AI Trainer - intelligently adapts challenge difficulty
/// based on user performance history
class AITrainerService {
  static final AITrainerService instance = AITrainerService._();
  AITrainerService._();

  final Random _random = Random();

  /// Generate a challenge adapted to user's skill level
  Challenge generateChallenge({
    required UserStats stats,
    required AppSettings settings,
    required ChallengeMode mode,
  }) {
    final noteCount = _computeNoteCount(stats, settings);
    final notes = _selectNotes(stats, settings, noteCount);
    final difficulty = _mapToDifficulty(stats);

    return Challenge(
      notes: notes,
      mode: mode,
      difficulty: difficulty,
      createdAt: DateTime.now(),
    );
  }

  /// Choose random mode (listen vs read) weighted by performance
  ChallengeMode randomMode(UserStats stats) {
    // If user performs better in one mode, lean toward the weaker one
    double listenAcc = stats.listenModeAttempts > 0
        ? stats.listenModeCorrect / stats.listenModeAttempts
        : 0.5;
    double readAcc = stats.readModeAttempts > 0
        ? stats.readModeCorrect / stats.readModeAttempts
        : 0.5;

    // Weak mode gets 60% chance, strong mode gets 40%
    double listenWeight = readAcc > listenAcc ? 0.6 : 0.4;
    return _random.nextDouble() < listenWeight
        ? ChallengeMode.listen
        : ChallengeMode.read;
  }

  /// AI Insight message based on performance
  String generateInsight(UserStats stats) {
    final recent = stats.recentAccuracy;
    final streak = stats.currentStreak;
    final weakNotes = stats.weakestNotes;

    if (stats.sessionCount == 0) {
      return '🎹 Chào mừng! Hãy bắt đầu với những nốt cơ bản. Nhấn ▶ để nghe và cảm nhận.';
    }

    if (streak >= 5) {
      return '🔥 Chuỗi $streak lần đúng liên tiếp! Tuyệt vời — bạn đang trong trạng thái tốt nhất.';
    }

    if (recent >= 85) {
      return '🌟 Chính xác ${recent.toStringAsFixed(0)}%! Bạn đã sẵn sàng tăng độ khó lên ${stats.computedLevel.index + 2} nốt.';
    }

    if (recent >= 60) {
      return '📈 Tiến bộ tốt (${recent.toStringAsFixed(0)}%). Luyện tập đều đặn giúp bộ nhớ cơ bắp phát triển.';
    }

    if (weakNotes.isNotEmpty) {
      final noteNames = weakNotes.map((midi) {
        const names = {60:'C4',62:'D4',64:'E4',65:'F4',67:'G4',69:'A4',71:'B4',72:'C5',
                        61:'C#4',63:'D#4',66:'F#4',68:'G#4',70:'A#4'};
        return names[midi] ?? '?';
      }).join(', ');
      return '💡 Nốt yếu nhất: $noteNames. Hãy luyện chậm với 1 nốt trước khi tăng số lượng.';
    }

    if (recent < 40) {
      return '🎯 Bắt đầu với 1 nốt. Nghe → hát theo → bấm. Cảm âm cần thời gian, đừng vội.';
    }

    return '🎵 Luyện tập đều đặn mỗi lần mở điện thoại. Sau 30 ngày, tai bạn sẽ khác hoàn toàn!';
  }

  // --- Private ---

  int _computeNoteCount(UserStats stats, AppSettings settings) {
    if (settings.aiMode == 'fixed') {
      return 1 + _random.nextInt(settings.maxNotes);
    }

    if (settings.aiMode == 'progressive') {
      final progressLevel = (stats.sessionCount / 8).floor().clamp(0, settings.maxNotes - 1);
      return progressLevel + 1;
    }

    // Adaptive mode
    final recent = stats.recentAccuracy / 100.0;
    final sessions = stats.sessionCount;

    if (sessions < 5) return 1;

    int baseCount;
    if (recent >= 0.85) {
      // Doing great → increase challenge
      baseCount = min(settings.maxNotes, 3 + (sessions ~/ 15));
    } else if (recent >= 0.65) {
      baseCount = max(1, min(settings.maxNotes, 2 + _random.nextInt(2)));
    } else if (recent >= 0.45) {
      baseCount = max(1, min(settings.maxNotes, 1 + _random.nextInt(2)));
    } else {
      baseCount = 1; // Struggling → keep it simple
    }

    return baseCount.clamp(1, settings.maxNotes);
  }

  List<MusicalNote> _selectNotes(
    UserStats stats,
    AppSettings settings,
    int count,
  ) {
    List<MusicalNote> pool = settings.includeBlackKeys
        ? NoteConstants.octaveNotes
        : NoteConstants.whiteNotes;

    // Adaptive: prioritize weakest notes
    if (settings.aiMode == 'adaptive' && stats.sessionCount > 10) {
      final weakNotes = stats.weakestNotes;
      if (weakNotes.isNotEmpty && _random.nextDouble() < 0.4) {
        // Include at least one weak note
        final weakPool = pool.where((n) => weakNotes.contains(n.midiNumber)).toList();
        if (weakPool.isNotEmpty) {
          final selected = <MusicalNote>[weakPool[_random.nextInt(weakPool.length)]];
          while (selected.length < count) {
            selected.add(pool[_random.nextInt(pool.length)]);
          }
          return selected;
        }
      }
    }

    final selected = <MusicalNote>[];
    for (int i = 0; i < count; i++) {
      selected.add(pool[_random.nextInt(pool.length)]);
    }
    return selected;
  }

  DifficultyLevel _mapToDifficulty(UserStats stats) {
    switch (stats.computedLevel) {
      case DifficultyLevelStats.beginner: return DifficultyLevel.beginner;
      case DifficultyLevelStats.developing: return DifficultyLevel.developing;
      case DifficultyLevelStats.intermediate: return DifficultyLevel.intermediate;
      case DifficultyLevelStats.advanced: return DifficultyLevel.advanced;
      case DifficultyLevelStats.master: return DifficultyLevel.master;
    }
  }
}

// Alias to avoid circular import issue
typedef DifficultyLevelStats = DifficultyLevel;
