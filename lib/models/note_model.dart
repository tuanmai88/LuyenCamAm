import 'package:flutter/material.dart';

enum NoteAccidental { natural, sharp, flat }
enum ClefType { treble, bass }

class MusicalNote {
  final String name;       // C, D, E, F, G, A, B
  final NoteAccidental accidental;
  final int octave;
  final int midiNumber;

  const MusicalNote({
    required this.name,
    required this.accidental,
    required this.octave,
    required this.midiNumber,
  });

  String get displayName {
    final acc = accidental == NoteAccidental.sharp ? '♯'
        : accidental == NoteAccidental.flat ? '♭' : '';
    return '$name$acc$octave';
  }

  String get shortName {
    final acc = accidental == NoteAccidental.sharp ? '#'
        : accidental == NoteAccidental.flat ? 'b' : '';
    return '$name$acc';
  }

  double get frequency => 440.0 * pow2((midiNumber - 69) / 12.0);

  static double pow2(double exp) => exp >= 0
      ? _pow2Pos(exp)
      : 1.0 / _pow2Pos(-exp);

  static double _pow2Pos(double exp) {
    double result = 1.0;
    double base = 2.0;
    while (exp > 0) {
      if (exp >= 1) { result *= base; exp -= 1; }
      else { result *= (1 + exp * 0.693147); break; }
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is MusicalNote && other.midiNumber == midiNumber;

  @override
  int get hashCode => midiNumber.hashCode;

  @override
  String toString() => displayName;
}

// All notes in one octave (C4 to C5)
class NoteConstants {
  static const List<MusicalNote> octaveNotes = [
    MusicalNote(name: 'C',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 60),
    MusicalNote(name: 'C',  accidental: NoteAccidental.sharp,   octave: 4, midiNumber: 61),
    MusicalNote(name: 'D',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 62),
    MusicalNote(name: 'D',  accidental: NoteAccidental.sharp,   octave: 4, midiNumber: 63),
    MusicalNote(name: 'E',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 64),
    MusicalNote(name: 'F',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 65),
    MusicalNote(name: 'F',  accidental: NoteAccidental.sharp,   octave: 4, midiNumber: 66),
    MusicalNote(name: 'G',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 67),
    MusicalNote(name: 'G',  accidental: NoteAccidental.sharp,   octave: 4, midiNumber: 68),
    MusicalNote(name: 'A',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 69),
    MusicalNote(name: 'A',  accidental: NoteAccidental.sharp,   octave: 4, midiNumber: 70),
    MusicalNote(name: 'B',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 71),
    MusicalNote(name: 'C',  accidental: NoteAccidental.natural, octave: 5, midiNumber: 72),
  ];

  static const List<MusicalNote> whiteNotes = [
    MusicalNote(name: 'C',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 60),
    MusicalNote(name: 'D',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 62),
    MusicalNote(name: 'E',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 64),
    MusicalNote(name: 'F',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 65),
    MusicalNote(name: 'G',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 67),
    MusicalNote(name: 'A',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 69),
    MusicalNote(name: 'B',  accidental: NoteAccidental.natural, octave: 4, midiNumber: 71),
    MusicalNote(name: 'C',  accidental: NoteAccidental.natural, octave: 5, midiNumber: 72),
  ];

  static const List<MusicalNote> blackNotes = [
    MusicalNote(name: 'C',  accidental: NoteAccidental.sharp, octave: 4, midiNumber: 61),
    MusicalNote(name: 'D',  accidental: NoteAccidental.sharp, octave: 4, midiNumber: 63),
    MusicalNote(name: 'F',  accidental: NoteAccidental.sharp, octave: 4, midiNumber: 66),
    MusicalNote(name: 'G',  accidental: NoteAccidental.sharp, octave: 4, midiNumber: 68),
    MusicalNote(name: 'A',  accidental: NoteAccidental.sharp, octave: 4, midiNumber: 70),
  ];

  // Staff Y position for treble clef (line index from bottom)
  // Line 1 (bottom) = E4, Line 2 = G4, Line 3 = B4, Line 4 = D5, Line 5 = F5
  static const Map<int, double> staffLinePositions = {
    60: 7.0,   // C4 - ledger line below
    61: 6.5,   // C#4
    62: 6.0,   // D4
    63: 5.5,   // D#4
    64: 5.0,   // E4 - bottom line
    65: 4.5,   // F4
    66: 4.0,   // F#4 - 1st space
    67: 3.5,   // G4 - 2nd line
    68: 3.0,   // G#4
    69: 2.5,   // A4 - 2nd space
    70: 2.0,   // A#4
    71: 1.5,   // B4 - 3rd line (middle)
    72: 1.0,   // C5 - 3rd space
  };

  static MusicalNote? fromMidi(int midi) {
    try {
      return octaveNotes.firstWhere((n) => n.midiNumber == midi);
    } catch (_) {
      return null;
    }
  }

  static bool isBlackKey(int midi) {
    return blackNotes.any((n) => n.midiNumber == midi);
  }
}

// Challenge model
class Challenge {
  final List<MusicalNote> notes;
  final ChallengeMode mode;
  final DifficultyLevel difficulty;
  final DateTime createdAt;

  const Challenge({
    required this.notes,
    required this.mode,
    required this.difficulty,
    required this.createdAt,
  });

  int get noteCount => notes.length;
}

enum ChallengeMode { listen, read }

enum DifficultyLevel {
  beginner(1, 'Người mới', 1, 2),
  developing(2, 'Đang phát triển', 1, 3),
  intermediate(3, 'Trung cấp', 2, 4),
  advanced(4, 'Nâng cao', 3, 6),
  master(5, 'Bậc thầy', 4, 7);

  final int level;
  final String label;
  final int minNotes;
  final int maxNotes;

  const DifficultyLevel(this.level, this.label, this.minNotes, this.maxNotes);
}

// Key press state for piano UI
enum KeyState { idle, pressed, correctFlash, wrongFlash }
