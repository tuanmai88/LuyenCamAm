import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/note_model.dart';
import '../utils/app_theme.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(userStatsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        title: const Text(
          'THỐNG KÊ',
          style: TextStyle(fontSize: 14, letterSpacing: 3, color: AppTheme.gold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textMuted, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Level card
          _LevelCard(stats: stats),
          const SizedBox(height: 16),

          // Overall stats
          _OverallStats(stats: stats),
          const SizedBox(height: 16),

          // Mode comparison
          _ModeComparison(stats: stats),
          const SizedBox(height: 16),

          // Note difficulty heatmap
          _NoteHeatmap(stats: stats),
          const SizedBox(height: 16),

          // Recent history
          _RecentHistory(stats: stats),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final stats;
  const _LevelCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final level = stats.computedLevel.index;
    const levelNames = ['Người mới', 'Đang phát triển', 'Trung cấp', 'Nâng cao', 'Bậc thầy'];
    const levelIcons = ['🌱', '🎵', '🎶', '🎸', '🎹'];
    final nextLevel = (level + 1).clamp(0, 4);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.gold.withOpacity(0.2),
            AppTheme.bgCard,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Text(levelIcons[level], style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          Text(
            levelNames[level].toUpperCase(),
            style: const TextStyle(
              fontSize: 16,
              color: AppTheme.gold,
              letterSpacing: 3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Level ${level + 1} / 5',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          // Progress to next level
          if (level < 4) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('→ ${levelNames[nextLevel]}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                Text('${stats.sessionCount} sessions',
                    style: const TextStyle(fontSize: 11, color: AppTheme.goldLight)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (stats.sessionCount % 10) / 10.0,
                backgroundColor: AppTheme.bgSurface,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gold),
                minHeight: 6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OverallStats extends StatelessWidget {
  final stats;
  const _OverallStats({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TỔNG QUAN',
              style: TextStyle(fontSize: 10, color: AppTheme.gold, letterSpacing: 2)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: [
              _BigStat('${stats.totalAttempts}', 'Tổng lần'),
              _BigStat(
                stats.totalAttempts > 0
                    ? '${stats.overallAccuracy.toStringAsFixed(1)}%'
                    : '—',
                'Chính xác',
              ),
              _BigStat('${stats.bestStreak}', 'Kỷ lục'),
              _BigStat('${stats.correctAttempts}', 'Đúng'),
              _BigStat(
                '${stats.totalAttempts - stats.correctAttempts}',
                'Sai',
              ),
              _BigStat('${stats.currentStreak}', 'Streak'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  final String value;
  final String label;
  const _BigStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20, color: AppTheme.goldLight, fontWeight: FontWeight.w300)),
            Text(label,
                style: const TextStyle(fontSize: 9, color: AppTheme.textMuted, letterSpacing: 0.5),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

class _ModeComparison extends StatelessWidget {
  final stats;
  const _ModeComparison({required this.stats});

  @override
  Widget build(BuildContext context) {
    final listenAcc = stats.listenModeAttempts > 0
        ? (stats.listenModeCorrect / stats.listenModeAttempts) * 100
        : 0.0;
    final readAcc = stats.readModeAttempts > 0
        ? (stats.readModeCorrect / stats.readModeAttempts) * 100
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SO SÁNH CHẾ ĐỘ',
              style: TextStyle(fontSize: 10, color: AppTheme.gold, letterSpacing: 2)),
          const SizedBox(height: 14),
          _ModeBar(
            icon: '👂',
            label: 'Nghe nốt',
            accuracy: listenAcc,
            attempts: stats.listenModeAttempts,
          ),
          const SizedBox(height: 12),
          _ModeBar(
            icon: '📜',
            label: 'Đọc nhạc',
            accuracy: readAcc,
            attempts: stats.readModeAttempts,
          ),
        ],
      ),
    );
  }
}

class _ModeBar extends StatelessWidget {
  final String icon;
  final String label;
  final double accuracy;
  final int attempts;

  const _ModeBar({
    required this.icon,
    required this.label,
    required this.accuracy,
    required this.attempts,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$icon  $label',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMain)),
              Text(
                attempts > 0 ? '${accuracy.toStringAsFixed(0)}% ($attempts lần)' : 'Chưa có dữ liệu',
                style: const TextStyle(fontSize: 11, color: AppTheme.goldLight),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: accuracy / 100,
              backgroundColor: AppTheme.bgSurface,
              valueColor: AlwaysStoppedAnimation<Color>(
                accuracy >= 70 ? AppTheme.correctGreen : AppTheme.gold,
              ),
              minHeight: 8,
            ),
          ),
        ],
      );
}

class _NoteHeatmap extends StatelessWidget {
  final stats;
  const _NoteHeatmap({required this.stats});

  @override
  Widget build(BuildContext context) {
    final noteNames = {
      60: 'C4', 61: 'C#', 62: 'D4', 63: 'D#', 64: 'E4',
      65: 'F4', 66: 'F#', 67: 'G4', 68: 'G#', 69: 'A4', 70: 'A#', 71: 'B4', 72: 'C5',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('HIỆU SUẤT TỪNG NỐT',
              style: TextStyle(fontSize: 10, color: AppTheme.gold, letterSpacing: 2)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            children: noteNames.entries.map((entry) {
              final midi = entry.key;
              final name = entry.value;
              final hits = (stats.noteHitCount as Map<int, int>)[midi] ?? 0;
              final misses = (stats.noteMissCount as Map<int, int>)[midi] ?? 0;
              final total = hits + misses;
              final acc = total > 0 ? hits / total : -1.0;

              Color color;
              if (acc < 0) {
                color = AppTheme.bgSurface;
              } else if (acc >= 0.8) {
                color = AppTheme.correctGreen.withOpacity(0.7);
              } else if (acc >= 0.5) {
                color = AppTheme.gold.withOpacity(0.6);
              } else {
                color = AppTheme.wrongRed.withOpacity(0.6);
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: color == AppTheme.bgSurface
                              ? AppTheme.staffLine
                              : color,
                          width: 1),
                    ),
                    child: Center(
                      child: total > 0
                          ? Text('${(acc * 100).toInt()}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600))
                          : const Text('—',
                              style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(name,
                      style: const TextStyle(
                          fontSize: 9, color: AppTheme.textMuted, letterSpacing: 0.3)),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Legend(color: AppTheme.correctGreen.withOpacity(0.7), label: '≥80%'),
              const SizedBox(width: 12),
              _Legend(color: AppTheme.gold.withOpacity(0.6), label: '50-79%'),
              const SizedBox(width: 12),
              _Legend(color: AppTheme.wrongRed.withOpacity(0.6), label: '<50%'),
              const SizedBox(width: 12),
              _Legend(color: AppTheme.bgSurface, label: 'Chưa thử'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.textMuted)),
        ],
      );
}

class _RecentHistory extends StatelessWidget {
  final stats;
  const _RecentHistory({required this.stats});

  @override
  Widget build(BuildContext context) {
    final history = (stats.recentHistory as List<bool>).reversed.take(15).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('LỊCH SỬ GẦN ĐÂY',
              style: TextStyle(fontSize: 10, color: AppTheme.gold, letterSpacing: 2)),
          const SizedBox(height: 12),
          if (history.isEmpty)
            const Text('Chưa có dữ liệu. Hãy bắt đầu luyện tập!',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted))
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: history.asMap().entries.map((e) {
                final isCorrect = e.value;
                final index = e.key;
                return Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCorrect
                        ? AppTheme.correctGreen.withOpacity(0.25)
                        : AppTheme.wrongRed.withOpacity(0.25),
                    border: Border.all(
                      color: isCorrect ? AppTheme.correctGreen : AppTheme.wrongRed,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isCorrect ? Icons.check : Icons.close,
                      size: 13,
                      color: isCorrect ? AppTheme.correctGreen : AppTheme.wrongRed,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
