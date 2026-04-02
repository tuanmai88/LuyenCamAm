import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../utils/app_theme.dart';
import '../services/lock_screen_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        title: const Text(
          'CÀI ĐẶT',
          style: TextStyle(
            fontSize: 14,
            letterSpacing: 3,
            color: AppTheme.gold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textMuted, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Lock screen ──────────────────────────────────────
          _SectionHeader('MÀN HÌNH KHÓA'),
          _SettingCard(children: [
            _SwitchTile(
              icon: Icons.lock_outline,
              title: 'Kích hoạt thử thách',
              subtitle: 'Hiện bài tập mỗi lần mở khóa máy',
              value: settings.enabled,
              onChanged: (v) async {
                if (v) {
                  final ok = await LockScreenService.instance.enable();
                  if (!ok && context.mounted) {
                    _showPermissionDialog(context);
                  }
                } else {
                  await LockScreenService.instance.disable();
                }
                notifier.setEnabled(v);
              },
            ),
            _SwitchTile(
              icon: Icons.shuffle,
              title: 'Chế độ ngẫu nhiên',
              subtitle: 'AI tự chọn Nghe hoặc Đọc',
              value: settings.randomMode,
              onChanged: notifier.setRandomMode,
            ),
          ]),

          const SizedBox(height: 16),

          // ── AI & Difficulty ──────────────────────────────────
          _SectionHeader('ĐỘ KHÓ & AI'),
          _SettingCard(children: [
            _DropdownTile(
              icon: Icons.psychology,
              title: 'Chế độ AI',
              value: settings.aiMode,
              items: const {
                'adaptive': '🧠 Thích ứng thông minh',
                'progressive': '📈 Tăng dần theo tiến độ',
                'fixed': '🎯 Cố định (tùy chỉnh)',
              },
              onChanged: notifier.setAiMode,
            ),
            _SliderTile(
              icon: Icons.piano,
              title: 'Số nốt tối đa',
              value: settings.maxNotes.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              displayValue: '${settings.maxNotes} nốt',
              onChanged: (v) => notifier.setMaxNotes(v.toInt()),
            ),
            _SwitchTile(
              icon: Icons.music_note,
              title: 'Bao gồm phím đen',
              subtitle: 'Thêm C#, D#, F#, G#, A#',
              value: settings.includeBlackKeys,
              onChanged: notifier.setIncludeBlackKeys,
            ),
          ]),

          const SizedBox(height: 16),

          // ── Audio ────────────────────────────────────────────
          _SectionHeader('ÂM THANH'),
          _SettingCard(children: [
            _DropdownTile(
              icon: Icons.speed,
              title: 'Tốc độ phát',
              value: settings.tempo,
              items: const {
                'slow': '🐢 Chậm (0.9s/nốt)',
                'normal': '🎵 Bình thường (0.55s/nốt)',
                'fast': '⚡ Nhanh (0.35s/nốt)',
              },
              onChanged: notifier.setTempo,
            ),
            _SliderTile(
              icon: Icons.volume_up,
              title: 'Âm lượng',
              value: settings.volume,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              displayValue: '${(settings.volume * 100).toInt()}%',
              onChanged: notifier.setVolume,
            ),
          ]),

          const SizedBox(height: 16),

          // ── Display ──────────────────────────────────────────
          _SectionHeader('HIỂN THỊ'),
          _SettingCard(children: [
            _SwitchTile(
              icon: Icons.label_outline,
              title: 'Hiển thị tên nốt',
              subtitle: 'Hiện C, D, E... trên bàn phím',
              value: settings.showNoteNames,
              onChanged: notifier.setShowNoteNames,
            ),
            _SwitchTile(
              icon: Icons.vibration,
              title: 'Rung phản hồi',
              subtitle: 'Rung nhẹ khi bấm phím',
              value: settings.hapticFeedback,
              onChanged: notifier.setHaptic,
            ),
          ]),

          const SizedBox(height: 16),

          // ── Reset ────────────────────────────────────────────
          _SectionHeader('DỮ LIỆU'),
          _SettingCard(children: [
            ListTile(
              leading: const Icon(Icons.refresh, color: AppTheme.wrongRed, size: 20),
              title: const Text(
                'Đặt lại thống kê',
                style: TextStyle(color: AppTheme.wrongRed, fontSize: 13),
              ),
              subtitle: const Text(
                'Xóa toàn bộ lịch sử luyện tập',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
              ),
              onTap: () => _confirmReset(context, ref),
            ),
          ]),

          const SizedBox(height: 32),

          // Version
          const Center(
            child: Text(
              'Ear Trainer v1.0.0  ♪  Made with ♥ in Flutter',
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.gold, width: 1),
        ),
        title: const Text(
          '⚙ Cần quyền Accessibility',
          style: TextStyle(color: AppTheme.gold, fontSize: 15),
        ),
        content: const Text(
          'Để kích hoạt thử thách khi mở khóa màn hình, hãy cấp quyền Accessibility Service cho Ear Trainer trong cài đặt hệ thống.\n\nCài đặt → Trợ năng → Ear Trainer → Bật',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Để sau', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              LockScreenService.instance.requestAccessibility();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold),
            child: const Text('Mở cài đặt',
                style: TextStyle(color: AppTheme.bgDark, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận đặt lại?',
            style: TextStyle(color: AppTheme.textMain, fontSize: 15)),
        content: const Text(
          'Toàn bộ dữ liệu luyện tập sẽ bị xóa vĩnh viễn.',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(userStatsProvider.notifier).resetStats();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.wrongRed),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Reusable setting tiles ──────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.gold,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _SettingCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: AppTheme.cardDecoration(),
        child: Column(
          children: children
              .map((c) => Column(
                    children: [
                      c,
                      if (c != children.last)
                        const Divider(
                          height: 1,
                          indent: 52,
                          color: Color(0x15FFFFFF),
                        ),
                    ],
                  ))
              .toList(),
        ),
      );
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
        secondary: Icon(icon, color: AppTheme.gold, size: 20),
        title: Text(title,
            style: const TextStyle(fontSize: 13, color: AppTheme.textMain)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted))
            : null,
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.gold,
        activeTrackColor: AppTheme.gold.withOpacity(0.3),
        inactiveTrackColor: AppTheme.bgSurface,
      );
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String> onChanged;

  const _DropdownTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppTheme.gold, size: 20),
        title: Text(title,
            style: const TextStyle(fontSize: 13, color: AppTheme.textMain)),
        trailing: DropdownButton<String>(
          value: value,
          dropdownColor: AppTheme.bgCard,
          underline: const SizedBox(),
          style: const TextStyle(fontSize: 12, color: AppTheme.goldLight),
          items: items.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMain)),
                  ))
              .toList(),
          onChanged: (v) => v != null ? onChanged(v) : null,
        ),
      );
}

class _SliderTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String displayValue;
  final ValueChanged<double> onChanged;

  const _SliderTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.displayValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppTheme.gold, size: 20),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 13, color: AppTheme.textMain)),
            Text(displayValue,
                style: const TextStyle(fontSize: 12, color: AppTheme.goldLight)),
          ],
        ),
        subtitle: SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.gold,
            inactiveTrackColor: AppTheme.gold.withOpacity(0.2),
            thumbColor: AppTheme.gold,
            overlayColor: AppTheme.gold.withOpacity(0.15),
            trackHeight: 3,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      );
}
