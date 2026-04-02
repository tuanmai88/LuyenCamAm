import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/user_stats.dart';
import 'models/settings_model.dart';
import 'screens/lock_screen_gate.dart';
import 'services/audio_service.dart';
import 'services/lock_screen_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Init Hive local database
  await Hive.initFlutter();
  Hive.registerAdapter(UserStatsAdapter());
  Hive.registerAdapter(AppSettingsAdapter());
  await Hive.openBox<UserStats>('user_stats');
  await Hive.openBox<AppSettings>('settings');

  // Init audio engine
  await AudioService.instance.init();

  // Start lock screen service
  await LockScreenService.instance.init();

  runApp(
    const ProviderScope(
      child: EarTrainerApp(),
    ),
  );
}

class EarTrainerApp extends ConsumerWidget {
  const EarTrainerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Ear Trainer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LockScreenGate(),
    );
  }
}
