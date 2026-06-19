import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/house_mascot.dart';
import 'login_screen.dart';

class RegisterSuccessScreen extends StatelessWidget {
  final String username;
  const RegisterSuccessScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFFE8F5E9), Color(0xFF4CB8B8)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(children: [
          const Spacer(),
          HouseMascot(size: 140)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -12, duration: 1200.ms),
          const SizedBox(height: 32),
          const Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E), size: 64)
              .animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const SizedBox(height: 16),
          const Text("Pendaftaran Berhasil!", textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1F)))
              .animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 8),
          Text("Selamat datang di RoomRise!\nAkun kamu sudah siap digunakan.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: "Poppins", fontSize: 14, color: Color(0xFF2E7D32), height: 1.6))
              .animate().fadeIn(delay: 400.ms),
          const Spacer(),
          SizedBox(width: double.infinity, height: 56,
            child: ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B3A1F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0),
              child: const Text("Masuk Sekarang", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            )).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3),
          const SizedBox(height: 16),
          const Text("RoomRise ada untuk Tumbuh Bersama",
              style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 16),
        ]),
      )),
    ),
  );
}
