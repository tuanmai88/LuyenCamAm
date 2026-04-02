import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/note_model.dart';
import '../providers/app_providers.dart';
import '../widgets/piano_keyboard.dart';
import '../widgets/musical_staff.dart';
import '../widgets/stats_widgets.dart';
import '../utils/app_theme.dart';
import 'settings_screen.dart';

class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  ChallengeMode _selectedMode = ChallengeMode.listen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startChallenge();
    });
  }

  void _startChallenge() {
    final settings = ref.read(settingsProvider);
    final mode = settings.randomMode
        ? AITrainerService.instance.randomMode(ref.read(userStatsProvider))
        : _selectedMode;

    setState(() => _selectedMode = mode);
    ref.read(challengeProvider.notifier).startNewChallenge(mode);

    if (mode == ChallengeMode.read) {
      // Read mode: just display, no need to play
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenge = ref.watch(challengeProvider);
    final stats = ref.watch(userStatsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Stack(
        children: [
          // Background decoration
          Positioned.fill(
            child: CustomPaint(painter: _BackgroundPainter()),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  _buildHeader(stats),
                  const SizedBox(height: 10),

                  // Stats
                  StatsBar(stats: stats)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.2, end: 0),
                  const SizedBox(height: 8),
                  const Divider(color: Color(0x20C9A84C), height: 1),
                  const SizedBox(height: 12),

                  // Mode selector
                  _buildModeSelector(settings),
                  const SizedBox(height: 14),

                  // Challenge area
                  _buildChallengeArea(challenge, settings),
                  const SizedBox(height: 10),

                  // Feedback
                  Center(
                    child: FeedbackBanner(
                      message: challenge.feedbackMessage.isEmpty
                          ? 'Sẵn sàng luyện tập...'
                          : challenge.feedbackMessage,
                      isCorrect: challenge.feedbackIsCorrect,
                      isIdle: challenge.status == ChallengeStatus.idle,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Piano keyboard
                  Center(
                    child: PianoKeyboard(
                      onKeyPressed: (note) {
                        ref.read(challengeProvider.notifier).onKeyPressed(note);
                      },
                      keyStates: challenge.keyStates,
                      showNoteNames: settings.showNoteNames,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 14),

                  // AI insight
                  AIInsightCard(
                    message: ref.read(challengeProvider.notifier).getAIInsight(),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 12),

                  // Action buttons
                  _buildActionButtons(challenge, settings),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Unlock celebration overlay
          if (challenge.status == ChallengeStatus.unlocking)
            UnlockCelebration(
              onDismiss: _startChallenge,
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '♪  EAR TRAINER',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 3,
                color: AppTheme.gold,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            LevelBadge(stats: stats),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              icon: const Icon(Icons.tune, color: AppTheme.textMuted, size: 22),
              tooltip: 'Cài đặt',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModeSelector(AppSettings settings) {
    return Row(
      children: [
        _ModeTab(
          label: '👂  Nghe',
          isActive: _selectedMode == ChallengeMode.listen,
          onTap: () {
            setState(() => _selectedMode = ChallengeMode.listen);
            ref.read(challengeProvider.notifier).startNewChallenge(ChallengeMode.listen);
          },
        ),
        const SizedBox(width: 8),
        _ModeTab(
          label: '📜  Đọc',
          isActive: _selectedMode == ChallengeMode.read,
          onTap: () {
            setState(() => _selectedMode = ChallengeMode.read);
            ref.read(challengeProvider.notifier).startNewChallenge(ChallengeMode.read);
          },
        ),
        const Spacer(),
        if (settings.randomMode)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
            ),
            child: const Text(
              '⚡ AI AUTO',
              style: TextStyle(
                fontSize: 9,
                color: AppTheme.goldLight,
                letterSpacing: 1.5,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChallengeArea(ChallengeState challenge, AppSettings settings) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          if (_selectedMode == ChallengeMode.listen)
            _buildListenMode(challenge, settings)
          else
            _buildReadMode(challenge, settings),

          const SizedBox(height: 10),

          // Progress dots
          if (challenge.challenge != null)
            ProgressDots(
              total: challenge.totalNotes,
              currentIndex: challenge.currentInputIndex,
              results: List.generate(
                challenge.totalNotes,
                (i) => i < challenge.userInput.length
                    ? (challenge.userInput[i] == challenge.challenge!.notes[i])
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildListenMode(ChallengeState challenge, AppSettings settings) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hearing, color: AppTheme.gold, size: 18),
            const SizedBox(width: 8),
            Text(
              challenge.challenge != null
                  ? 'Nghe & nhận diện ${challenge.totalNotes} nốt'
                  : 'Luyện khả năng nghe nốt',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PlayButton(
              isPlaying: challenge.isPlayingAudio,
              hasChallenge: challenge.challenge != null,
              onPressed: () {
                if (challenge.challenge == null) {
                  ref.read(challengeProvider.notifier)
                      .startNewChallenge(ChallengeMode.listen);
                }
                ref.read(challengeProvider.notifier).playChallenge();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReadMode(ChallengeState challenge, AppSettings settings) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.music_note, color: AppTheme.gold, size: 18),
            const SizedBox(width: 8),
            Text(
              challenge.challenge != null
                  ? 'Đọc và bấm đúng ${challenge.totalNotes} nốt'
                  : 'Luyện đọc nhạc',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (challenge.challenge != null)
          MusicalStaff(
            notes: challenge.challenge!.notes,
            userInput: challenge.userInput,
            showNoteNames: settings.showNoteNames,
          ),
      ],
    );
  }

  Widget _buildActionButtons(ChallengeState challenge, AppSettings settings) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              ref.read(challengeProvider.notifier).skipChallenge(_selectedMode);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.textMuted,
              side: const BorderSide(color: Color(0x30FFFFFF)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            child: const Text(
              'Bỏ qua',
              style: TextStyle(fontSize: 11, letterSpacing: 1.5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: (challenge.status == ChallengeStatus.success ||
                    challenge.status == ChallengeStatus.failure)
                ? _startChallenge
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.gold,
              foregroundColor: AppTheme.bgDark,
              disabledBackgroundColor: AppTheme.gold.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            child: const Text(
              'Thử thách mới',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────

class _ModeTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.gold.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppTheme.gold.withOpacity(0.7)
                : AppTheme.gold.withOpacity(0.25),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? AppTheme.goldLight : AppTheme.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final bool isPlaying;
  final bool hasChallenge;
  final VoidCallback onPressed;

  const _PlayButton({
    required this.isPlaying,
    required this.hasChallenge,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isPlaying ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        decoration: BoxDecoration(
          gradient: isPlaying
              ? null
              : const LinearGradient(
                  colors: [AppTheme.gold, AppTheme.goldDim],
                ),
          color: isPlaying ? AppTheme.bgSurface : null,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isPlaying
              ? []
              : [
                  BoxShadow(
                    color: AppTheme.gold.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.graphic_eq : Icons.play_arrow_rounded,
              color: isPlaying ? AppTheme.textMuted : AppTheme.bgDark,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isPlaying
                  ? '♩ Đang phát...'
                  : hasChallenge
                      ? '↻  Nghe lại'
                      : '▶  Phát nốt nhạc',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: isPlaying ? AppTheme.textMuted : AppTheme.bgDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x08C9A84C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Subtle staff lines in background
    for (int i = 0; i < 8; i++) {
      final y = size.height * 0.15 + i * 12.0;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
