import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 1)
class AppSettings extends HiveObject {
  @HiveField(0)
  int maxNotes;

  @HiveField(1)
  String aiMode; // 'adaptive', 'fixed', 'progressive'

  @HiveField(2)
  String tempo;  // 'slow', 'normal', 'fast'

  @HiveField(3)
  bool showNoteNames;

  @HiveField(4)
  bool includeBlackKeys;

  @HiveField(5)
  bool enabled; // lock screen feature on/off

  @HiveField(6)
  bool randomMode; // true = random between listen/read

  @HiveField(7)
  double volume;

  @HiveField(8)
  bool hapticFeedback;

  AppSettings({
    this.maxNotes = 3,
    this.aiMode = 'adaptive',
    this.tempo = 'normal',
    this.showNoteNames = true,
    this.includeBlackKeys = false,
    this.enabled = true,
    this.randomMode = true,
    this.volume = 0.8,
    this.hapticFeedback = true,
  });

  double get tempoDelay {
    switch (tempo) {
      case 'slow': return 0.9;
      case 'fast': return 0.35;
      default: return 0.55;
    }
  }

  AppSettings copyWith({
    int? maxNotes,
    String? aiMode,
    String? tempo,
    bool? showNoteNames,
    bool? includeBlackKeys,
    bool? enabled,
    bool? randomMode,
    double? volume,
    bool? hapticFeedback,
  }) {
    return AppSettings(
      maxNotes: maxNotes ?? this.maxNotes,
      aiMode: aiMode ?? this.aiMode,
      tempo: tempo ?? this.tempo,
      showNoteNames: showNoteNames ?? this.showNoteNames,
      includeBlackKeys: includeBlackKeys ?? this.includeBlackKeys,
      enabled: enabled ?? this.enabled,
      randomMode: randomMode ?? this.randomMode,
      volume: volume ?? this.volume,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    );
  }
}
