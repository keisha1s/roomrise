import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/house_mascot.dart';

class CheckEmailScreen extends StatelessWidget {
  final String email;
  const CheckEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFFE8F5E9), Color(0xFF81C784), Color(0xFF2E7D32)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0.0, 0.5, 1.0])),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(children: [
          const SizedBox(height: 16),
          const Align(alignment: Alignment.topLeft,
              child: Text("informasi", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.black54))),
          const Spacer(),
          // Envelope illustration
          Stack(alignment: Alignment.center, children: [
            Container(width: 200, height: 150,
              decoration: BoxDecoration(color: const Color(0xFF2E7D32).withValues(alpha: 0.8), borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                // Envelope flap
                CustomPaint(size: const Size(200, 60), painter: _EnvelopePainter()),
                const SizedBox(height: 0),
              ])),
            // House mascot on envelope
            Positioned(top: 10, child: HouseMascot(size: 80)
                .animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -8, duration: 1200.ms)),
          ]).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 32),
          const Text("Periksa email Anda!", textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1F)))
              .animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 12),
          Text("RoomRise telah mengirim anda instruksi pengaturan ulang kata sandi akun kepada email $email.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: "Poppins", fontSize: 14, color: Color(0xFF2E7D32), height: 1.6))
              .animate().fadeIn(delay: 400.ms),
          const Spacer(),
          SizedBox(width: double.infinity, height: 56,
            child: ElevatedButton(
              onPressed: () {
                // Buka email app
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B3A1F),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
              child: const Text("Buka email",
                  style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600, color: Colors.white, fontSize: 16)),
            )).animate().fadeIn(delay: 500.ms),
          const SizedBox(height: 20),
          const Text("RoomRise ada untuk Tumbuh Bersama",
              style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 24),
        ]),
      )),
    ),
  );
}

class _EnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4CAF50)..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }
  @override bool shouldRepaint(_) => false;
}
