import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/app_theme.dart';

class MusicalStaff extends StatelessWidget {
  final List<MusicalNote> notes;
  final List<MusicalNote> userInput;
  final bool showNoteNames;

  const MusicalStaff({
    super.key,
    required this.notes,
    required this.userInput,
    required this.showNoteNames,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: AppTheme.cardDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: CustomPaint(
        size: const Size(double.infinity, 84),
        painter: StaffPainter(
          notes: notes,
          userInput: userInput,
          showNoteNames: showNoteNames,
        ),
      ),
    );
  }
}

class StaffPainter extends CustomPainter {
  final List<MusicalNote> notes;
  final List<MusicalNote> userInput;
  final bool showNoteNames;

  StaffPainter({
    required this.notes,
    required this.userInput,
    required this.showNoteNames,
  });

  static const double lineSpacing = 8.0;
  static const double staffTop = 20.0; // Y of top staff line (F5)
  static const double clefWidth = 40.0;

  // Staff lines: F5, D5, B4, G4, E4 (top to bottom)
  // Y positions for each line
  List<double> get staffLineYs => List.generate(5, (i) => staffTop + i * lineSpacing);

  // Convert MIDI to Y position on staff
  double midiToY(int midi) {
    // Each step (line or space) = lineSpacing/2
    // Reference: E4 (midi 64) = bottom line = staffTop + 4*lineSpacing
    // C4 (midi 60) = one ledger below = staffTop + 5*lineSpacing
    const ref = 64; // E4 at bottom line
    final semitones = midi - ref;
    // Convert semitones to diatonic steps
    final steps = _semitonesToSteps(semitones);
    return staffTop + 4 * lineSpacing - steps * (lineSpacing / 2);
  }

  int _semitonesToSteps(int semitones) {
    // Map chromatic steps to diatonic steps
    final Map<int, int> chromToStep = {
      0: 0, 1: 0, 2: 1, 3: 1, 4: 2, 5: 3, 6: 3,
      7: 4, 8: 4, 9: 5, 10: 5, 11: 6, 12: 7
    };
    if (semitones == 0) return 0;
    final sign = semitones > 0 ? 1 : -1;
    final abs = semitones.abs();
    final octaves = abs ~/ 12;
    final remainder = abs % 12;
    final diatonicInOctave = chromToStep[remainder] ?? 0;
    return sign * (octaves * 7 + diatonicInOctave);
  }

  bool _needsLedgerBelow(int midi) => midi <= 62; // D4 or below
  bool _needsLedgerMiddle(int midi) => midi == 60 || midi == 61; // C4

  @override
  void paint(Canvas canvas, Size size) {
    final staffLinePaint = Paint()
      ..color = AppTheme.staffLine
      ..strokeWidth = 0.8;

    final notePaint = Paint()
      ..color = AppTheme.noteHead
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = AppTheme.noteHead
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final stemPaint = Paint()
      ..color = AppTheme.noteHead
      ..strokeWidth = 1.3;

    final ledgerPaint = Paint()
      ..color = AppTheme.staffLine
      ..strokeWidth = 0.8;

    final correctPaint = Paint()
      ..color = AppTheme.correctGreen
      ..style = PaintingStyle.fill;

    final width = size.width;
    final staffRight = width - 12;
    final staffLeft = clefWidth;

    // Draw staff lines
    for (final y in staffLineYs) {
      canvas.drawLine(Offset(staffLeft - 4, y), Offset(staffRight, y), staffLinePaint);
    }

    // Draw treble clef (simplified SVG-style path)
    _drawTrebleClef(canvas, 8, staffTop - 6);

    // Place notes
    if (notes.isEmpty) return;

    final noteSpacing = (staffRight - staffLeft - 20) / (notes.length + 1);

    for (int i = 0; i < notes.length; i++) {
      final note = notes[i];
      final x = staffLeft + 12 + noteSpacing * (i + 1);
      final y = midiToY(note.midiNumber);
      final isInputCorrect = i < userInput.length && userInput[i] == note;
      final hasInput = i < userInput.length;

      // Ledger lines
      if (_needsLedgerBelow(note.midiNumber)) {
        final ledgerY = staffTop + 4 * lineSpacing; // E4 line
        canvas.drawLine(
          Offset(x - 9, ledgerY + lineSpacing),
          Offset(x + 9, ledgerY + lineSpacing),
          ledgerPaint,
        );
      }

      // Draw accidental
      if (note.accidental == NoteAccidental.sharp) {
        _drawSharp(canvas, x - 12, y, notePaint);
      } else if (note.accidental == NoteAccidental.flat) {
        _drawFlat(canvas, x - 12, y, notePaint);
      }

      // Note head color
      final paint = hasInput ? (isInputCorrect ? correctPaint : notePaint) : notePaint;

      // Draw filled note head (oval)
      final rect = Rect.fromCenter(
        center: Offset(x, y),
        width: 10,
        height: 7.5,
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(-0.3);
      canvas.translate(-x, -y);
      canvas.drawOval(rect, paint);
      canvas.restore();

      // Stem (up)
      canvas.drawLine(
        Offset(x + 5, y),
        Offset(x + 5, y - 26),
        stemPaint,
      );

      // Note name below staff
      if (showNoteNames) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: note.shortName,
            style: TextStyle(
              fontSize: 9,
              color: AppTheme.textMuted,
              fontFamily: 'Lato',
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x - textPainter.width / 2, staffTop + 5 * lineSpacing + 2),
        );
      }
    }
  }

  void _drawTrebleClef(Canvas canvas, double x, double y) {
    final paint = Paint()
      ..color = AppTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Simplified treble clef
    path.moveTo(x + 12, y + 38);
    path.cubicTo(x + 2, y + 28, x + 2, y + 10, x + 12, y + 4);
    path.cubicTo(x + 22, y - 2, x + 30, y + 6, x + 28, y + 16);
    path.cubicTo(x + 26, y + 26, x + 16, y + 30, x + 12, y + 38);
    path.cubicTo(x + 8, y + 46, x + 10, y + 54, x + 14, y + 56);
    path.lineTo(x + 14, y + 62);
    path.cubicTo(x + 14, y + 70, x + 4, y + 72, x + 4, y + 66);
    canvas.drawPath(path, paint);

    // Dot
    canvas.drawCircle(
      Offset(x + 14, y + 64),
      2,
      Paint()..color = AppTheme.gold,
    );
  }

  void _drawSharp(Canvas canvas, double x, double y, Paint paint) {
    final p = Paint()
      ..color = AppTheme.noteHead
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    // Two vertical lines
    canvas.drawLine(Offset(x + 3, y - 5), Offset(x + 3, y + 5), p);
    canvas.drawLine(Offset(x + 7, y - 5), Offset(x + 7, y + 5), p);
    // Two horizontal lines
    canvas.drawLine(Offset(x + 1, y - 2), Offset(x + 9, y - 2), p);
    canvas.drawLine(Offset(x + 1, y + 2), Offset(x + 9, y + 2), p);
  }

  void _drawFlat(Canvas canvas, double x, double y, Paint paint) {
    final p = Paint()
      ..color = AppTheme.noteHead
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(x + 4, y - 6), Offset(x + 4, y + 4), p);
    final path = Path();
    path.moveTo(x + 4, y - 1);
    path.cubicTo(x + 10, y - 1, x + 10, y + 5, x + 4, y + 4);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(StaffPainter oldDelegate) {
    return oldDelegate.notes != notes ||
        oldDelegate.userInput != userInput ||
        oldDelegate.showNoteNames != showNoteNames;
  }
}
