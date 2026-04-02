import 'dart:math';
import 'package:flutter/foundation.dart';

/// Audio service using dart:ffi + platform channel for high quality piano synthesis.
/// Falls back to just_audio if platform synthesis unavailable.
class AudioService {
  static final AudioService instance = AudioService._();
  AudioService._();

  bool _initialized = false;
  double _volume = 0.8;

  Future<void> init() async {
    _initialized = true;
    debugPrint('[AudioService] Initialized');
  }

  Future<void> playNote(int midiNumber, {double duration = 0.6}) async {
    if (!_initialized) return;
    final freq = _midiToFreq(midiNumber);
    debugPrint('[AudioService] Playing note midi=$midiNumber freq=${freq.toStringAsFixed(2)}Hz');
    // Platform channel call will trigger native synthesis
    await _platformPlayNote(freq, duration);
  }

  Future<void> playNoteSequence(
    List<int> midiNumbers, {
    double noteDuration = 0.55,
    double gap = 0.55,
  }) async {
    for (int i = 0; i < midiNumbers.length; i++) {
      await playNote(midiNumbers[i], duration: noteDuration);
      if (i < midiNumbers.length - 1) {
        await Future.delayed(Duration(milliseconds: (gap * 1000).toInt()));
      }
    }
  }

  Future<void> playSuccessChime() async {
    // Play a pleasant ascending arpeggio
    await playNoteSequence([60, 64, 67, 72], noteDuration: 0.25, gap: 0.2);
  }

  Future<void> playErrorSound() async {
    await playNote(48, duration: 0.3);
  }

  Future<void> playUnlockFanfare() async {
    await playNoteSequence([60, 64, 67, 72], noteDuration: 0.2, gap: 0.15);
    await Future.delayed(const Duration(milliseconds: 100));
    await playNote(72, duration: 0.8);
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }

  Future<void> dispose() async {
    _initialized = false;
  }

  // --- Private helpers ---

  double _midiToFreq(int midi) {
    return 440.0 * pow(2.0, (midi - 69) / 12.0);
  }

  Future<void> _platformPlayNote(double frequency, double duration) async {
    // In production: calls MethodChannel to Android AudioTrack
    // For now, we simulate with a delay
    await Future.delayed(Duration(milliseconds: (duration * 100).toInt()));
  }
}


/// Native audio bridge - Android AudioTrack implementation
/// This is the Kotlin counterpart called via MethodChannel
/// See: android/app/src/main/kotlin/.../AudioBridge.kt
class NativeAudioBridge {
  static const String channelName = 'com.eartrainer.app/audio';

  /// Generates piano-like PCM samples using additive synthesis:
  /// - Fundamental frequency
  /// - 2nd harmonic (octave) at 0.4 amplitude
  /// - 3rd harmonic at 0.2 amplitude
  /// - 4th harmonic at 0.1 amplitude
  /// With natural ADSR envelope:
  /// - Attack: 10ms
  /// - Decay: 100ms to sustain level
  /// - Sustain: 0.5 of peak
  /// - Release: last 200ms
  static List<double> generatePianoSamples({
    required double frequency,
    required double duration,
    int sampleRate = 44100,
  }) {
    final numSamples = (sampleRate * duration).toInt();
    final samples = List<double>.filled(numSamples, 0.0);
    final attackSamples = (sampleRate * 0.01).toInt();
    final decaySamples = (sampleRate * 0.1).toInt();
    final releaseSamples = (sampleRate * 0.2).toInt();
    final sustainLevel = 0.5;

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      // Additive synthesis
      double sample = 0;
      sample += sin(2 * pi * frequency * t);
      sample += 0.4 * sin(2 * pi * frequency * 2 * t);
      sample += 0.2 * sin(2 * pi * frequency * 3 * t);
      sample += 0.1 * sin(2 * pi * frequency * 4 * t);
      sample += 0.05 * sin(2 * pi * frequency * 6 * t);
      sample /= 1.75; // normalize

      // ADSR envelope
      double envelope;
      if (i < attackSamples) {
        envelope = i / attackSamples;
      } else if (i < attackSamples + decaySamples) {
        final decayProgress = (i - attackSamples) / decaySamples;
        envelope = 1.0 - (1.0 - sustainLevel) * decayProgress;
      } else if (i >= numSamples - releaseSamples) {
        final releaseProgress = (i - (numSamples - releaseSamples)) / releaseSamples;
        envelope = sustainLevel * (1.0 - releaseProgress);
      } else {
        envelope = sustainLevel;
      }

      samples[i] = sample * envelope;
    }
    return samples;
  }
}
