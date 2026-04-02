import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_providers.dart';
import '../utils/app_theme.dart';
import 'challenge_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(userStatsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            expandedHeight: 120,
            backgroundColor: AppTheme.bgDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '♪  EAR TRAINER',
                      style: TextStyle(
                        fontSize: 22,
                        letterSpacing: 4,
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Trợ lý luyện cảm âm thông minh',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart, color: AppTheme.textMuted),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StatsScreen()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: AppTheme.textMuted),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick stats
                _QuickStatsGrid(stats: stats)
                    .animate()
                    .fadeIn(duration: 400.ms),
                const SizedBox(height: 20),

                // Start button
                _StartPracticeButton(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChallengeScreen()),
                  ),
                ).animate().fadeIn(delay: 100.ms).scale(
                      begin: const Offset(0.95, 0.95),
                      duration: 300.ms,
                    ),
                const SizedBox(height: 16),

                // Lock screen toggle
                _LockScreenCard(
                  enabled: settings.enabled,
                  onToggle: (val) => ref.read(settingsProvider.notifier).setEnabled(val),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 16),

                // Weekly progress
                _WeeklyProgress(stats: stats)
                    .animate()
                    .fadeIn(delay: 300.ms),
                const SizedBox(height: 16),

                // Tips
                _PracticeTips(stats: stats)
                    .animate()
                    .fadeIn(delay: 400.ms),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatsGrid extends StatelessWidget {
  final stats;

  const _QuickStatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.9,
      children: [
        _StatTile('${stats.sessionCount}', 'Sessions', '🎵'),
        _StatTile(
          stats.totalAttempts > 0
              ? '${stats.overallAccuracy.toStringAsFixed(0)}%'
              : '—',
          'Chính xác',
          '🎯',
        ),
        _StatTile('${stats.currentStreak}', 'Streak', '🔥'),
        _StatTile('${stats.bestStreak}', 'Kỷ lục', '⭐'),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final String icon;

  const _StatTile(this.value, this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              color: AppTheme.goldLight,
              fontWeight: FontWeight.w300,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StartPracticeButton extends StatelessWidget {
  final VoidCallback onTap;

  const _StartPracticeButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A2010), Color(0xFF1A1A2E)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.gold.withOpacity(0.15),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.gold.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold.withOpacity(0.6)),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: AppTheme.gold,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BẮT ĐẦU LUYỆN TẬP',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.goldLight,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Nghe nốt • Đọc nhạc • Mở khóa',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.gold,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _LockScreenCard extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _LockScreenCard({required this.enabled, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: enabled
                  ? AppTheme.gold.withOpacity(0.2)
                  : AppTheme.bgSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              enabled ? Icons.lock_open : Icons.lock,
              color: enabled ? AppTheme.gold : AppTheme.textMuted,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thử thách khi mở khóa',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMain,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled
                      ? 'Đang hoạt động — mỗi lần mở máy là một bài tập'
                      : 'Tắt — nhấn để kích hoạt',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeColor: AppTheme.gold,
            activeTrackColor: AppTheme.gold.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgress extends StatelessWidget {
  final stats;

  const _WeeklyProgress({required this.stats});

  @override
  Widget build(BuildContext context) {
    final history = stats.recentHistory as List<bool>;
    final last7 = history.length > 7 ? history.sublist(history.length - 7) : history;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'KẾT QUẢ GẦN ĐÂY',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.gold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final hasData = i < last7.length;
              final correct = hasData ? last7[i] : null;

              return Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: correct == null
                          ? AppTheme.bgSurface
                          : correct
                              ? AppTheme.correctGreen.withOpacity(0.3)
                              : AppTheme.wrongRed.withOpacity(0.3),
                      border: Border.all(
                        color: correct == null
                            ? AppTheme.staffLine
                            : correct
                                ? AppTheme.correctGreen
                                : AppTheme.wrongRed,
                        width: 1,
                      ),
                    ),
                    child: correct == null
                        ? null
                        : Icon(
                            correct ? Icons.check : Icons.close,
                            size: 14,
                            color: correct
                                ? AppTheme.correctGreen
                                : AppTheme.wrongRed,
                          ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PracticeTips extends StatelessWidget {
  final stats;

  const _PracticeTips({required this.stats});

  @override
  Widget build(BuildContext context) {
    const tips = [
      ('🎵', 'Luyện mỗi ngày', 'Chỉ cần 5 phút/ngày — mỗi lần mở điện thoại là 1 bài tập!'),
      ('👂', 'Nghe chủ động', 'Khi nghe nhạc, thử nhận ra các nốt đơn lẻ.'),
      ('🎹', 'Bắt đầu chậm', 'Bắt đầu với 1 nốt, thành thạo rồi mới tăng dần.'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MẸO LUYỆN TẬP',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.gold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          ...tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.$1, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.$2,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMain,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            tip.$3,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
