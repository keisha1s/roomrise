import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';

enum MoodType { before, after }

class MoodCheckScreen extends StatefulWidget {
  final MoodType type;
  final Function(int mood) onSubmit;
  const MoodCheckScreen({super.key, required this.type, required this.onSubmit});
  @override
  State<MoodCheckScreen> createState() => _MoodCheckScreenState();
}

class _MoodCheckScreenState extends State<MoodCheckScreen> {
  int _selectedMood = 3;

  final List<Map<String, dynamic>> _moods = [
    {"face": _MoodFace.terrible, "label": "Sangat Buruk", "value": 1, "color": Color(0xFFEF4444)},
    {"face": _MoodFace.bad, "label": "Buruk", "value": 2, "color": Color(0xFFF97316)},
    {"face": _MoodFace.neutral, "label": "Biasa", "value": 3, "color": Color(0xFFEAB308)},
    {"face": _MoodFace.good, "label": "Baik", "value": 4, "color": Color(0xFF22C55E)},
    {"face": _MoodFace.great, "label": "Sangat Baik", "value": 5, "color": Color(0xFF4CB8B8)},
  ];

  @override
  Widget build(BuildContext context) {
    final isBefore = widget.type == MoodType.before;
    final selectedMood = _moods.firstWhere((m) => m["value"] == _selectedMood);
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: BoxDecoration(gradient: LinearGradient(
          colors: isBefore
              ? [const Color(0xFFE0F7FA), const Color(0xFF4CB8B8)]
              : [const Color(0xFFE8F5E9), const Color(0xFF22C55E)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            const SizedBox(height: 20),
            Text(isBefore ? "Sebelum Mulai..." : "Setelah Beres-beres!",
                style: const TextStyle(fontFamily: "Poppins", fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 8),
            Text(isBefore ? "Gimana perasaanmu\nsekarang?" : "Gimana perasaanmu\nsetelah beres-beres?",
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: "Poppins", fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 8),
            Text(isBefore ? "Ceritakan kondisimu sebelum memulai decluttering" : "Apakah ruanganmu lebih nyaman sekarang?",
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.white70, height: 1.5)),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _moods.map((m) {
                final isSelected = _selectedMood == m["value"];
                final color = m["color"] as Color;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = m["value"] as int),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 68 : 54,
                    height: isSelected ? 68 : 54,
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? color : Colors.transparent, width: 3)),
                    child: Center(child: CustomPaint(
                      size: Size(isSelected ? 36 : 28, isSelected ? 36 : 28),
                      painter: _MoodPainter(face: m["face"] as _MoodFace, color: color))),
                  ),
                );
              }).toList()),
            const SizedBox(height: 20),
            Text(selectedMood["label"] as String,
                style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600,
                    color: selectedMood["color"] as Color)),
            const Spacer(),
            SizedBox(width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: () => widget.onSubmit(_selectedMood),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B3A1F),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                child: Text(isBefore ? "Mulai Quest" : "Selesai!",
                    style: const TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
              )),
            const SizedBox(height: 16),
          ]),
        )),
      ),
    );
  }
}

enum _MoodFace { terrible, bad, neutral, good, great }

class _MoodPainter extends CustomPainter {
  final _MoodFace face;
  final Color color;
  const _MoodPainter({required this.face, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final strokePaint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = size.width * 0.08..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Face circle
    paint.color = color.withValues(alpha: 0.15);
    canvas.drawCircle(Offset(cx, cy), r, paint);

    // Eyes
    paint.color = color;
    final eyeY = cy - r * 0.2;
    final eyeR = r * 0.1;
    final eyeOff = r * 0.28;
    canvas.drawCircle(Offset(cx - eyeOff, eyeY), eyeR, paint);
    canvas.drawCircle(Offset(cx + eyeOff, eyeY), eyeR, paint);

    // Mouth
    final mouthY = cy + r * 0.2;
    final mouthW = r * 0.4;
    final path = Path();

    switch (face) {
      case _MoodFace.terrible:
        // Very sad
        path.moveTo(cx - mouthW, mouthY + r * 0.1);
        path.quadraticBezierTo(cx, mouthY - r * 0.25, cx + mouthW, mouthY + r * 0.1);
        // X eyes
        strokePaint.strokeWidth = size.width * 0.07;
        canvas.drawLine(Offset(cx - eyeOff - eyeR, eyeY - eyeR), Offset(cx - eyeOff + eyeR, eyeY + eyeR), strokePaint);
        canvas.drawLine(Offset(cx - eyeOff + eyeR, eyeY - eyeR), Offset(cx - eyeOff - eyeR, eyeY + eyeR), strokePaint);
        canvas.drawLine(Offset(cx + eyeOff - eyeR, eyeY - eyeR), Offset(cx + eyeOff + eyeR, eyeY + eyeR), strokePaint);
        canvas.drawLine(Offset(cx + eyeOff + eyeR, eyeY - eyeR), Offset(cx + eyeOff - eyeR, eyeY + eyeR), strokePaint);
        break;
      case _MoodFace.bad:
        path.moveTo(cx - mouthW, mouthY + r * 0.08);
        path.quadraticBezierTo(cx, mouthY - r * 0.15, cx + mouthW, mouthY + r * 0.08);
        break;
      case _MoodFace.neutral:
        path.moveTo(cx - mouthW, mouthY);
        path.lineTo(cx + mouthW, mouthY);
        break;
      case _MoodFace.good:
        path.moveTo(cx - mouthW, mouthY - r * 0.05);
        path.quadraticBezierTo(cx, mouthY + r * 0.2, cx + mouthW, mouthY - r * 0.05);
        break;
      case _MoodFace.great:
        path.moveTo(cx - mouthW, mouthY - r * 0.1);
        path.quadraticBezierTo(cx, mouthY + r * 0.3, cx + mouthW, mouthY - r * 0.1);
        // Star eyes
        paint.color = color;
        _drawStar(canvas, Offset(cx - eyeOff, eyeY), eyeR * 1.5, paint);
        _drawStar(canvas, Offset(cx + eyeOff, eyeY), eyeR * 1.5, paint);
        break;
    }

    if (face != _MoodFace.terrible) {
      canvas.drawPath(path, strokePaint);
    } else {
      canvas.drawPath(path, strokePaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * 3.14159) / 5 - 3.14159 / 2;
      final x = center.dx + r * 0.8 * (i == 0 ? 1 : (i % 2 == 0 ? 0.4 : 1)) * cos(angle);
      final y = center.dy + r * 0.8 * (i == 0 ? 1 : (i % 2 == 0 ? 0.4 : 1)) * sin(angle);
      if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  double cos(double angle) => (angle == 0) ? 1.0 : (angle == 3.14159) ? -1.0 : _cos(angle);
  double sin(double angle) => _sin(angle);
  double _cos(double x) { double r = 1, t = 1; for (int i = 1; i <= 10; i++) { t *= -x * x / (2 * i * (2 * i - 1)); r += t; } return r; }
  double _sin(double x) { double r = x, t = x; for (int i = 1; i <= 10; i++) { t *= -x * x / ((2 * i) * (2 * i + 1)); r += t; } return r; }

  @override
  bool shouldRepaint(_MoodPainter old) => old.face != face || old.color != color;
}
