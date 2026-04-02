import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'challenge_screen.dart';
import 'home_screen.dart';
import '../providers/app_providers.dart';
import '../services/lock_screen_service.dart';

/// Entry point - decides whether to show challenge or normal home
class LockScreenGate extends ConsumerWidget {
  const LockScreenGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    // If lock screen feature is enabled and this is a lock screen trigger,
    // show challenge. Otherwise show home.
    // In production, this logic is driven by Android's accessibility service
    // intercepting the power button / screen on event.
    if (settings.enabled) {
      return const ChallengeScreen();
    }

    return const HomeScreen();
  }
}
