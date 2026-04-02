import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note_model.dart';
import '../providers/app_providers.dart';
import '../utils/app_theme.dart';

class PianoKeyboard extends ConsumerStatefulWidget {
  final Function(MusicalNote note) onKeyPressed;
  final Map<int, KeyState> keyStates;
  final bool showNoteNames;

  const PianoKeyboard({
    super.key,
    required this.onKeyPressed,
    required this.keyStates,
    required this.showNoteNames,
  });

  @override
  ConsumerState<PianoKeyboard> createState() => _PianoKeyboardState();
}

class _PianoKeyboardState extends ConsumerState<PianoKeyboard> {
  static const double whiteKeyWidth = 40.0;
  static const double whiteKeyHeight = 120.0;
  static const double blackKeyWidth = 26.0;
  static const double blackKeyHeight = 76.0;
  static const int whiteKeyCount = 8;

  // Black key offsets relative to white keys (index in white keys array)
  static const List<_BlackKeyLayout> blackKeyLayouts = [
    _BlackKeyLayout(whiteIndex: 0, note: NoteConstants.octaveNotes, midiOffset: 1), // C#
    _BlackKeyLayout(whiteIndex: 1, note: NoteConstants.octaveNotes, midiOffset: 3), // D#
    _BlackKeyLayout(whiteIndex: 3, note: NoteConstants.octaveNotes, midiOffset: 6), // F#
    _BlackKeyLayout(whiteIndex: 4, note: NoteConstants.octaveNotes, midiOffset: 8), // G#
    _BlackKeyLayout(whiteIndex: 5, note: NoteConstants.octaveNotes, midiOffset: 10), // A#
  ];

  final Map<int, bool> _pressedKeys = {};

  @override
  Widget build(BuildContext context) {
    final totalWidth = whiteKeyWidth * whiteKeyCount;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gold.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppTheme.gold.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'PIANO  C4 → C5',
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 3,
              color: AppTheme.textMuted,
              fontFamily: 'Lato',
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: totalWidth,
            height: whiteKeyHeight + 4,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // White keys
                Row(
                  children: List.generate(
                    NoteConstants.whiteNotes.length,
                    (i) => _buildWhiteKey(NoteConstants.whiteNotes[i], i),
                  ),
                ),
                // Black keys
                ..._buildBlackKeys(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteKey(MusicalNote note, int index) {
    final state = widget.keyStates[note.midiNumber] ?? KeyState.idle;
    final isPressed = _pressedKeys[note.midiNumber] == true;

    Color keyColor;
    switch (state) {
      case KeyState.correctFlash:
        keyColor = AppTheme.correctGreen.withOpacity(0.7);
        break;
      case KeyState.wrongFlash:
        keyColor = AppTheme.wrongRed.withOpacity(0.6);
        break;
      case KeyState.pressed:
        keyColor = AppTheme.pianoWhite.withOpacity(0.7);
        break;
      default:
        keyColor = isPressed
            ? const Color(0xFFD4C5A9)
            : AppTheme.pianoWhite;
    }

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressedKeys[note.midiNumber] = true);
        if (ref.read(settingsProvider).hapticFeedback) {
          HapticFeedback.lightImpact();
        }
        widget.onKeyPressed(note);
      },
      onTapUp: (_) => setState(() => _pressedKeys.remove(note.midiNumber)),
      onTapCancel: () => setState(() => _pressedKeys.remove(note.midiNumber)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: whiteKeyWidth,
        height: whiteKeyHeight,
        decoration: BoxDecoration(
          color: keyColor,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(5),
            bottomRight: Radius.circular(5),
          ),
          border: Border.all(color: const Color(0xFF888888), width: 0.5),
          boxShadow: isPressed
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(1, 3),
                    blurRadius: 3,
                  ),
                ],
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: widget.showNoteNames
                ? Text(
                    note.name,
                    style: TextStyle(
                      fontSize: 9,
                      color: const Color(0xFF666666),
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBlackKeys() {
    final blacks = <Widget>[];
    final blackNoteData = [
      (midiNumber: 61, whiteIndex: 0),  // C#4 between C and D
      (midiNumber: 63, whiteIndex: 1),  // D#4 between D and E
      (midiNumber: 66, whiteIndex: 3),  // F#4 between F and G
      (midiNumber: 68, whiteIndex: 4),  // G#4 between G and A
      (midiNumber: 70, whiteIndex: 5),  // A#4 between A and B
    ];

    for (final bk in blackNoteData) {
      final note = NoteConstants.fromMidi(bk.midiNumber);
      if (note == null) continue;

      final leftOffset = bk.whiteIndex * whiteKeyWidth + whiteKeyWidth - blackKeyWidth / 2;
      final state = widget.keyStates[note.midiNumber] ?? KeyState.idle;
      final isPressed = _pressedKeys[note.midiNumber] == true;

      Color keyColor;
      switch (state) {
        case KeyState.correctFlash:
          keyColor = AppTheme.correctGreen.withOpacity(0.85);
          break;
        case KeyState.wrongFlash:
          keyColor = AppTheme.wrongRed.withOpacity(0.8);
          break;
        default:
          keyColor = isPressed
              ? const Color(0xFF4A4A6A)
              : AppTheme.pianoBlack;
      }

      blacks.add(
        Positioned(
          left: leftOffset,
          top: 0,
          child: GestureDetector(
            onTapDown: (_) {
              setState(() => _pressedKeys[note.midiNumber] = true);
              if (ref.read(settingsProvider).hapticFeedback) {
                HapticFeedback.mediumImpact();
              }
              widget.onKeyPressed(note);
            },
            onTapUp: (_) => setState(() => _pressedKeys.remove(note.midiNumber)),
            onTapCancel: () => setState(() => _pressedKeys.remove(note.midiNumber)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 60),
              width: blackKeyWidth,
              height: blackKeyHeight,
              decoration: BoxDecoration(
                color: keyColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
                border: Border.all(color: Colors.black, width: 1),
                boxShadow: isPressed
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(1, 4),
                          blurRadius: 4,
                        ),
                      ],
              ),
              child: widget.showNoteNames
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          note.shortName,
                          style: const TextStyle(
                            fontSize: 7,
                            color: Color(0xFFBBBBBB),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
    }
    return blacks;
  }
}

class _BlackKeyLayout {
  final int whiteIndex;
  final List<MusicalNote> note;
  final int midiOffset;
  const _BlackKeyLayout({
    required this.whiteIndex,
    required this.note,
    required this.midiOffset,
  });
}
