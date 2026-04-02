import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/user_stats.dart';
import '../utils/app_theme.dart';

class StatsBar extends StatelessWidget {
  final UserStats stats;

  const StatsBar({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatCard(
          value: stats.currentStreak.toString(),
          label: 'STREAK',
          icon: '🔥',
          highlight: stats.currentStreak >= 3,
        ),
        _StatCard(
          value: stats.totalAttempts > 0
              ? '${stats.overallAccuracy.toStringAsFixed(0)}%'
              : '—',
          label: 'CHÍNH XÁC',
          icon: '🎯',
        ),
        _StatCard(
          value: stats.sessionCount.toString(),
          label: 'SESSION',
          icon: '♪',
        ),
        _StatCard(
          value: stats.bestStreak.toString(),
          label: 'KỶ LỤC',
          icon: '⭐',
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final String icon;
  final bool highlight;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            color: highlight ? AppTheme.goldLight : AppTheme.textMain,
            letterSpacing: 1,
            fontFamily: 'Lato',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: AppTheme.textMuted,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class ProgressDots extends StatelessWidget {
  final int total;
  final int currentIndex;
  final List<bool?> results; // null = pending, true = correct, false = wrong

  const ProgressDots({
    super.key,
    required this.total,
    required this.currentIndex,
    required this.results,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final result = i < results.length ? results[i] : null;
        final isActive = i == currentIndex;

        Color dotColor;
        if (result == true) {
          dotColor = AppTheme.correctGreen;
        } else if (result == false) {
          dotColor = AppTheme.wrongRed;
        } else if (isActive) {
          dotColor = AppTheme.gold;
        } else {
          dotColor = AppTheme.gold.withOpacity(0.2);
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 12 : 10,
          height: isActive ? 12 : 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotColor,
            border: Border.all(
              color: AppTheme.gold.withOpacity(0.6),
              width: 1,
            ),
            boxShadow: isActive
                ? [BoxShadow(color: AppTheme.gold.withOpacity(0.5), blurRadius: 6)]
                : [],
          ),
        );
      }),
    );
  }
}

class FeedbackBanner extends StatelessWidget {
  final String message;
  final bool isCorrect;
  final bool isIdle;

  const FeedbackBanner({
    super.key,
    required this.message,
    required this.isCorrect,
    required this.isIdle,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    Color borderColor;

    if (isIdle) {
      textColor = AppTheme.textMuted;
      bgColor = Colors.transparent;
      borderColor = Colors.transparent;
    } else if (isCorrect) {
      textColor = AppTheme.correctGreen;
      bgColor = AppTheme.correctGreen.withOpacity(0.1);
      borderColor = AppTheme.correctGreen.withOpacity(0.3);
    } else {
      textColor = AppTheme.wrongRed;
      bgColor = AppTheme.wrongRed.withOpacity(0.1);
      borderColor = AppTheme.wrongRed.withOpacity(0.3);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 14,
          color: textColor,
          letterSpacing: 0.5,
          fontFamily: 'Lato',
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class LevelBadge extends StatelessWidget {
  final UserStats stats;

  const LevelBadge({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final level = stats.computedLevel;
    const labels = [
      'Người mới bắt đầu',
      'Đang phát triển',
      'Trung cấp',
      'Nâng cao',
      'Bậc thầy',
    ];
    const icons = ['🌱', '🎵', '🎶', '🎸', '🎹'];
    final idx = level.index.clamp(0, 4);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.gold, width: 1),
      ),
      child: Text(
        '${icons[idx]}  Lv.${idx + 1} ${labels[idx]}',
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.goldLight,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class AIInsightCard extends StatelessWidget {
  final String message;

  const AIInsightCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.gold.withOpacity(0.07),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        border: const Border(
          left: BorderSide(color: AppTheme.gold, width: 2),
        ),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.goldLight,
          height: 1.5,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class UnlockCelebration extends StatelessWidget {
  final VoidCallback onDismiss;

  const UnlockCelebration({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🔓',
                style: TextStyle(fontSize: 64),
              )
                  .animate()
                  .scale(begin: const Offset(0.3, 0.3), duration: 400.ms, curve: Curves.elasticOut),
              const SizedBox(height: 16),
              const Text(
                'MỞ KHÓA',
                style: TextStyle(
                  fontSize: 24,
                  color: AppTheme.gold,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w300,
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms)
                  .slideY(begin: 0.3, end: 0),
              const SizedBox(height: 8),
              const Text(
                'Tuyệt vời!',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 32),
              Text(
                'Nhấn bất kỳ để tiếp tục',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted.withOpacity(0.5),
                  letterSpacing: 1,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
                  .fadeIn(duration: 800.ms),
            ],
          ),
        ),
      ),
    );
  }
}
