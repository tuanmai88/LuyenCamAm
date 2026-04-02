import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/user_stats.dart';
import '../models/settings_model.dart';
import '../models/note_model.dart';
import '../services/ai_trainer_service.dart';
import '../services/audio_service.dart';

// ── Settings ───────────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(_loadFromHive());

  static AppSettings _loadFromHive() {
    final box = Hive.box<AppSettings>('settings');
    return box.get('settings') ?? AppSettings();
  }

  Future<void> update(AppSettings newSettings) async {
    state = newSettings;
    final box = Hive.box<AppSettings>('settings');
    await box.put('settings', newSettings);
    AudioService.instance.setVolume(newSettings.volume);
  }

  Future<void> setMaxNotes(int val) => update(state.copyWith(maxNotes: val));
  Future<void> setAiMode(String val) => update(state.copyWith(aiMode: val));
  Future<void> setTempo(String val) => update(state.copyWith(tempo: val));
  Future<void> setShowNoteNames(bool val) => update(state.copyWith(showNoteNames: val));
  Future<void> setIncludeBlackKeys(bool val) => update(state.copyWith(includeBlackKeys: val));
  Future<void> setEnabled(bool val) => update(state.copyWith(enabled: val));
  Future<void> setRandomMode(bool val) => update(state.copyWith(randomMode: val));
  Future<void> setVolume(double val) => update(state.copyWith(volume: val));
  Future<void> setHaptic(bool val) => update(state.copyWith(hapticFeedback: val));
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);

// ── User Stats ─────────────────────────────────────────────────────────────

class UserStatsNotifier extends StateNotifier<UserStats> {
  UserStatsNotifier() : super(_loadFromHive());

  static UserStats _loadFromHive() {
    final box = Hive.box<UserStats>('user_stats');
    return box.get('stats') ?? UserStats();
  }

  Future<void> _save() async {
    final box = Hive.box<UserStats>('user_stats');
    await box.put('stats', state);
  }

  Future<void> recordAttempt({
    required bool correct,
    required bool isListenMode,
    required List<int> notesMidi,
  }) async {
    state.recordAttempt(
      correct: correct,
      isListenMode: isListenMode,
      notesMidi: notesMidi,
    );
    state = UserStats(
      totalAttempts: state.totalAttempts,
      correctAttempts: state.correctAttempts,
      currentStreak: state.currentStreak,
      bestStreak: state.bestStreak,
      sessionCount: state.sessionCount,
      recentHistory: List.from(state.recentHistory),
      listenModeAttempts: state.listenModeAttempts,
      listenModeCorrect: state.listenModeCorrect,
      readModeAttempts: state.readModeAttempts,
      readModeCorrect: state.readModeCorrect,
      noteHitCount: Map.from(state.noteHitCount),
      noteMissCount: Map.from(state.noteMissCount),
      lastPlayedAt: state.lastPlayedAt,
      totalDaysPlayed: state.totalDaysPlayed,
    );
    await _save();
  }

  Future<void> resetStats() async {
    state = UserStats();
    await _save();
  }
}

final userStatsProvider = StateNotifierProvider<UserStatsNotifier, UserStats>(
  (ref) => UserStatsNotifier(),
);

// ── Challenge State ────────────────────────────────────────────────────────

enum ChallengeStatus { idle, playing, listening, success, failure, unlocking }

class ChallengeState {
  final Challenge? challenge;
  final List<MusicalNote> userInput;
  final ChallengeStatus status;
  final String feedbackMessage;
  final bool feedbackIsCorrect;
  final Map<int, KeyState> keyStates;
  final bool isPlayingAudio;

  const ChallengeState({
    this.challenge,
    this.userInput = const [],
    this.status = ChallengeStatus.idle,
    this.feedbackMessage = '',
    this.feedbackIsCorrect = false,
    this.keyStates = const {},
    this.isPlayingAudio = false,
  });

  ChallengeState copyWith({
    Challenge? challenge,
    List<MusicalNote>? userInput,
    ChallengeStatus? status,
    String? feedbackMessage,
    bool? feedbackIsCorrect,
    Map<int, KeyState>? keyStates,
    bool? isPlayingAudio,
  }) {
    return ChallengeState(
      challenge: challenge ?? this.challenge,
      userInput: userInput ?? this.userInput,
      status: status ?? this.status,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      feedbackIsCorrect: feedbackIsCorrect ?? this.feedbackIsCorrect,
      keyStates: keyStates ?? this.keyStates,
      isPlayingAudio: isPlayingAudio ?? this.isPlayingAudio,
    );
  }

  int get currentInputIndex => userInput.length;
  bool get isComplete => challenge != null && userInput.length >= challenge!.noteCount;
  int get totalNotes => challenge?.noteCount ?? 0;
}

class ChallengeNotifier extends StateNotifier<ChallengeState> {
  final Ref _ref;

  ChallengeNotifier(this._ref) : super(const ChallengeState());

  void startNewChallenge(ChallengeMode mode) {
    final stats = _ref.read(userStatsProvider);
    final settings = _ref.read(settingsProvider);
    final challenge = AITrainerService.instance.generateChallenge(
      stats: stats,
      settings: settings,
      mode: mode,
    );

    state = ChallengeState(
      challenge: challenge,
      status: ChallengeStatus.idle,
      feedbackMessage: mode == ChallengeMode.listen
          ? 'Nhấn ▶ để nghe nốt nhạc'
          : 'Nhìn khuông nhạc và bấm đúng thứ tự',
    );
  }

  Future<void> playChallenge() async {
    if (state.challenge == null) return;
    if (state.isPlayingAudio) return;

    final settings = _ref.read(settingsProvider);
    final notes = state.challenge!.notes;

    state = state.copyWith(
      status: ChallengeStatus.playing,
      isPlayingAudio: true,
      userInput: [],
      feedbackMessage: '♩ Đang phát...',
      keyStates: {},
    );

    await AudioService.instance.playNoteSequence(
      notes.map((n) => n.midiNumber).toList(),
      gap: settings.tempoDelay,
    );

    state = state.copyWith(
      status: ChallengeStatus.listening,
      isPlayingAudio: false,
      feedbackMessage: 'Hãy bấm ${notes.length} nốt bạn vừa nghe...',
    );
  }

  Future<void> onKeyPressed(MusicalNote note) async {
    final ch = state.challenge;
    if (ch == null) return;
    if (state.status != ChallengeStatus.listening &&
        state.status != ChallengeStatus.idle &&
        ch.mode != ChallengeMode.read) return;
    if (state.status == ChallengeStatus.success ||
        state.status == ChallengeStatus.failure) return;

    // For read mode, accept input anytime
    if (ch.mode == ChallengeMode.read &&
        state.status == ChallengeStatus.idle) {
      state = state.copyWith(status: ChallengeStatus.listening);
    }

    // Play note sound
    AudioService.instance.playNote(note.midiNumber);

    final expectedNote = ch.notes[state.currentInputIndex];
    final newInput = [...state.userInput, note];
    final isCorrect = note.midiNumber == expectedNote.midiNumber;

    // Update key flash
    final newKeyStates = Map<int, KeyState>.from(state.keyStates);
    newKeyStates[note.midiNumber] = isCorrect ? KeyState.correctFlash : KeyState.wrongFlash;
    if (!isCorrect) newKeyStates[expectedNote.midiNumber] = KeyState.wrongFlash;

    state = state.copyWith(
      userInput: newInput,
      keyStates: newKeyStates,
    );

    // Clear flash after 350ms
    await Future.delayed(const Duration(milliseconds: 350));
    final clearedKeys = Map<int, KeyState>.from(state.keyStates);
    clearedKeys.remove(note.midiNumber);
    clearedKeys.remove(expectedNote.midiNumber);
    state = state.copyWith(keyStates: clearedKeys);

    if (!isCorrect) {
      // Wrong answer
      await _handleFailure(ch.notes.map((n) => n.midiNumber).toList());
      return;
    }

    if (newInput.length >= ch.noteCount) {
      // All correct!
      await _handleSuccess(ch.notes.map((n) => n.midiNumber).toList());
    } else {
      state = state.copyWith(
        feedbackMessage: 'Tiếp tục... (${newInput.length}/${ch.noteCount})',
      );
    }
  }

  Future<void> _handleSuccess(List<int> midiNotes) async {
    await _ref.read(userStatsProvider.notifier).recordAttempt(
      correct: true,
      isListenMode: state.challenge!.mode == ChallengeMode.listen,
      notesMidi: midiNotes,
    );

    state = state.copyWith(
      status: ChallengeStatus.success,
      feedbackMessage: '✓ Chính xác! Tuyệt vời!',
      feedbackIsCorrect: true,
    );

    AudioService.instance.playSuccessChime();

    // Check if should show unlock animation
    final stats = _ref.read(userStatsProvider);
    if (stats.currentStreak % 3 == 0 && stats.currentStreak > 0) {
      await Future.delayed(const Duration(milliseconds: 800));
      state = state.copyWith(status: ChallengeStatus.unlocking);
      await AudioService.instance.playUnlockFanfare();
    }
  }

  Future<void> _handleFailure(List<int> midiNotes) async {
    await _ref.read(userStatsProvider.notifier).recordAttempt(
      correct: false,
      isListenMode: state.challenge!.mode == ChallengeMode.listen,
      notesMidi: midiNotes,
    );

    final correctNames = state.challenge!.notes
        .map((n) => n.shortName)
        .join(' → ');

    state = state.copyWith(
      status: ChallengeStatus.failure,
      feedbackMessage: 'Sai! Đáp án: $correctNames',
      feedbackIsCorrect: false,
    );

    AudioService.instance.playErrorSound();

    // Replay correct notes after failure
    if (state.challenge!.mode == ChallengeMode.listen) {
      await Future.delayed(const Duration(milliseconds: 1000));
      final settings = _ref.read(settingsProvider);
      await AudioService.instance.playNoteSequence(
        midiNotes,
        gap: settings.tempoDelay * 1.3,
      );
    }
  }

  void skipChallenge(ChallengeMode mode) {
    startNewChallenge(mode);
  }

  String getAIInsight() {
    final stats = _ref.read(userStatsProvider);
    return AITrainerService.instance.generateInsight(stats);
  }
}

final challengeProvider =
    StateNotifierProvider<ChallengeNotifier, ChallengeState>(
  (ref) => ChallengeNotifier(ref),
);

// ── Current mode ───────────────────────────────────────────────────────────

final currentModeProvider = StateProvider<ChallengeMode>((ref) {
  return ChallengeMode.listen;
});
