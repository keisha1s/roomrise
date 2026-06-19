import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';
import '../../services/local_streak_service.dart';
import '../../widgets/house_mascot.dart';
import '../dashboard/main_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { super.initState(); _navigate(); }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    final token = await ApiService.getToken();
    if (!mounted) return;

    if (token != null) {
      // Ambil username dari profile lalu set prefix user
      try {
        final profile = await ApiService.getProfile();
        final username = profile["username"] ?? profile["email"] ?? "user";
        await LocalStreakService.setCurrentUser(username);
      } catch (_) {}
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const MainScreen()));
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8BC34A), Color(0xFF2E7D32), Color(0xFF1B5E20)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        HouseMascot(size: 140).animate().scale(duration: 700.ms, curve: Curves.elasticOut),
        const SizedBox(height: 24),
        const Text('RoomRise',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white))
            .animate().fadeIn(delay: 400.ms),
        const Text('Mulai dari Satu Barang Hari Ini',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 14, color: Colors.white70))
            .animate().fadeIn(delay: 600.ms),
      ])),
    ),
  );
}