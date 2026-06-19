import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:developer' as developer;
import 'screens/auth/splash_screen.dart';
import 'theme/app_theme.dart';
import 'services/local_streak_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    developer.log("Firebase initialized");
  } catch (e) {
    developer.log("Firebase init error: $e");
  }
  await LocalStreakService.initUser();
  runApp(const RoomRiseApp());
}

class RoomRiseApp extends StatelessWidget {
  const RoomRiseApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "RoomRise",
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    home: const SplashScreen(),
  );
}