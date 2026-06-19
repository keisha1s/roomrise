import "dart:async";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "../../constants/app_colors.dart";

class DecisionBridgeScreen extends StatelessWidget {
  final VoidCallback onContinue;
  final VoidCallback onBreak;

  const DecisionBridgeScreen({super.key, required this.onContinue, required this.onBreak});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFF1B3A1F), Color(0xFF2E7D32)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(children: [
          const Spacer(),
          const Text("??", style: TextStyle(fontSize: 80)).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 24),
          const Text("Kamu Sepertinya\nSedang Lelah...", textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 12),
          const Text("Tidak apa-apa. Kamu tidak harus sempurna setiap hari.\nMau tetap lanjut beres-beres, atau ambil jeda dulu?",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", fontSize: 14, color: Colors.white70, height: 1.6)),
          const Spacer(),
          SizedBox(width: double.infinity, height: 56,
            child: ElevatedButton.icon(
              onPressed: onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0),
              icon: const Icon(Icons.cleaning_services_rounded, color: Colors.white),
              label: const Text("Lanjut Beres-beres", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            )),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 56,
            child: OutlinedButton.icon(
              onPressed: onBreak,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              icon: const Icon(Icons.self_improvement_rounded, color: Colors.white70),
              label: const Text("Ambil Jeda Dulu", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white70)),
            )),
          const SizedBox(height: 32),
        ]),
      )),
    ),
  );
}

class MentalBreakScreen extends StatefulWidget {
  final VoidCallback onDone;
  const MentalBreakScreen({super.key, required this.onDone});
  @override
  State<MentalBreakScreen> createState() => _MentalBreakScreenState();
}

class _MentalBreakScreenState extends State<MentalBreakScreen> with SingleTickerProviderStateMixin {
  late AnimationController _breathCtrl;
  int _seconds = 60;
  Timer? _timer;
  bool _isInhale = true;
  int _breathSeconds = 0;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          setState(() => _isInhale = false);
          _breathCtrl.reverse();
        } else if (s == AnimationStatus.dismissed) {
          setState(() => _isInhale = true);
          _breathCtrl.forward();
        }
      });
    _breathCtrl.forward();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds > 0) {
        setState(() { _seconds--; _breathSeconds++; });
      } else {
        _timer?.cancel();
        widget.onDone();
      }
    });
  }

  @override
  void dispose() { _breathCtrl.dispose(); _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFF0D1B2A), Color(0xFF1B3A4B)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Column(children: [
        const SizedBox(height: 40),
        const Text("Mental Break", style: TextStyle(fontFamily: "Poppins", fontSize: 14, color: Colors.white54)),
        const SizedBox(height: 8),
        const Text("Tarik Napas, Tenangkan Diri", textAlign: TextAlign.center,
            style: TextStyle(fontFamily: "Poppins", fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        const Spacer(),
        // Breathing animation
        AnimatedBuilder(
          animation: _breathCtrl,
          builder: (_, __) {
            final size = 150.0 + (_breathCtrl.value * 80);
            return Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: size, height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.3),
                  boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2 + _breathCtrl.value * 0.3), blurRadius: 30 + _breathCtrl.value * 20, spreadRadius: 10)]),
                child: Center(child: Container(width: size * 0.6, height: size * 0.6,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary.withValues(alpha: 0.6)),
                  child: const Center(child: Icon(Icons.air_rounded, size: 40, color: Colors.white))))),
              const SizedBox(height: 24),
              Text(_isInhale ? "Tarik napas..." : "Hembuskan...",
                  style: const TextStyle(fontFamily: "Poppins", fontSize: 18, color: Colors.white70)),
            ]);
          }),
        const Spacer(),
        // Timer
        Text("$_seconds detik tersisa",
            style: const TextStyle(fontFamily: "Poppins", fontSize: 16, color: Colors.white54)),
        const SizedBox(height: 16),
        // Progress
        Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
          child: ClipRRect(borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (60 - _seconds) / 60,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 8))),
        const SizedBox(height: 32),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              Icon(Icons.info_outline_rounded, color: Colors.white54, size: 18),
              SizedBox(width: 8),
              Expanded(child: Text("Streak kamu aman hari ini. Istirahat sejenak adalah hal yang bijak.",
                  style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.white54, height: 1.4))),
            ]))),
        const SizedBox(height: 32),
      ])),
    ),
  );
}


