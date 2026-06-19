import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/local_streak_service.dart';
import '../../widgets/house_mascot.dart';
import '../auth/welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _loading = true;
  File? _avatarFile;
  int _streakTerbaik = 0;
  int _totalHari = 0;
  int _xp = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final bestStreak = await LocalStreakService.getBestStreak();
    final totalDays = await LocalStreakService.getTotalDays();
    final xp = await LocalStreakService.getCompanionXp();

    try {
      final p = await ApiService.getProfile();
      setState(() {
        _user = UserModel.fromJson(p);
        _streakTerbaik = bestStreak;
        _totalHari = totalDays;
        _xp = xp;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _streakTerbaik = bestStreak;
        _totalHari = totalDays;
        _xp = xp;
        _loading = false;
      });
    }
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _avatarFile = File(img.path));
  }

  Future<void> _editUsername() async {
    final ctrl = TextEditingController(text: _user?.username ?? "");
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Username",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(fontFamily: "Poppins"),
          decoration: InputDecoration(
            hintText: "Username baru",
            filled: true, fillColor: AppColors.background,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal",
                style: TextStyle(fontFamily: "Poppins"))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text("Simpan",
                style: TextStyle(fontFamily: "Poppins", color: Colors.white))),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      try {
        await ApiService.updateUsername(result);
        _load();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Username berhasil diubah!"),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating));
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Gagal mengubah username"),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating));
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Keluar",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        content: const Text("Apakah kamu yakin ingin keluar?",
            style: TextStyle(fontFamily: "Poppins")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal",
                style: TextStyle(fontFamily: "Poppins"))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text("Keluar",
                style: TextStyle(fontFamily: "Poppins", color: Colors.white))),
        ],
      ),
    );
    if (confirm == true) {
      await LocalStreakService.clearCurrentUser(); // ← tambahan ini
      await AuthService.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = (_xp ~/ 100) + 1;
    final xpInLevel = _xp % 100;

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFB8E6C4), Color(0xFF8FD4A0), Color(0xFF6BBF85)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
              child: SafeArea(
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back_ios_rounded,
                              color: Color(0xFF2D5A3D), size: 22)),
                        const Text("Profil",
                            style: TextStyle(fontFamily: "Poppins",
                                fontSize: 18, fontWeight: FontWeight.w700,
                                color: Color(0xFF2D5A3D))),
                        GestureDetector(
                          onTap: _logout,
                          child: const Icon(Icons.logout_rounded,
                              color: Color(0xFF2D5A3D), size: 22)),
                      ],
                    )),
                  Expanded(child: RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(children: [
                        const SizedBox(height: 8),
                        Text("Halo, ${_user?.username ?? "User"}!",
                            style: const TextStyle(fontFamily: "Poppins",
                                fontSize: 24, fontWeight: FontWeight.w700,
                                color: Color(0xFF2D5A3D)))
                          .animate().fadeIn().slideY(begin: 0.2),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _pickAvatar,
                          child: Container(
                            width: 120, height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.4),
                              border: Border.all(color: Colors.white, width: 3)),
                            child: _avatarFile != null
                                ? ClipOval(child: Image.file(_avatarFile!,
                                    fit: BoxFit.cover))
                                : ClipOval(child: HouseMascot(size: 100)),
                          )).animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _editUsername,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D5A3D),
                              borderRadius: BorderRadius.circular(25)),
                            child: Text(_user?.username ?? "Nama Pengguna",
                                style: const TextStyle(fontFamily: "Poppins",
                                    fontSize: 16, fontWeight: FontWeight.w600,
                                    color: Colors.white)))),
                        const SizedBox(height: 24),
                        Row(children: [
                          Expanded(child: _StatCard(
                              icon: Icons.emoji_events_rounded,
                              iconColor: const Color(0xFFD4A017),
                              value: "$_streakTerbaik",
                              label: "Streak Terbaik")),
                          const SizedBox(width: 16),
                          Expanded(child: _StatCard(
                              icon: Icons.calendar_month_rounded,
                              iconColor: const Color(0xFF4CB8B8),
                              value: "$_totalHari",
                              label: "Total Hari")),
                        ]).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(16)),
                          child: Column(children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                              Text("Level $level",
                                  style: const TextStyle(fontFamily: "Poppins",
                                      fontSize: 13, fontWeight: FontWeight.w600,
                                      color: Color(0xFF2D5A3D))),
                              Text("$xpInLevel/100 XP",
                                  style: const TextStyle(fontFamily: "Poppins",
                                      fontSize: 12,
                                      color: Color(0xFF2D5A3D))),
                            ]),
                            const SizedBox(height: 8),
                            LinearPercentIndicator(
                              lineHeight: 10,
                              percent: xpInLevel / 100,
                              progressColor: const Color(0xFF4CB8B8),
                              backgroundColor: Colors.white.withValues(alpha: 0.5),
                              barRadius: const Radius.circular(8),
                              padding: EdgeInsets.zero),
                          ])).animate(delay: 300.ms).fadeIn(),
                        const SizedBox(height: 32),
                        const Text("RoomRise ada untuk Tumbuh Bersama",
                            style: TextStyle(fontFamily: "Poppins",
                                fontSize: 12,
                                color: Color(0xFF2D5A3D))),
                        const SizedBox(height: 24),
                      ]),
                    ),
                  )),
                ]),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value, label;
  const _StatCard({required this.icon, required this.iconColor,
      required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
    child: Column(children: [
      Icon(icon, color: iconColor, size: 32),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(fontFamily: "Poppins", fontSize: 28,
          fontWeight: FontWeight.w700, color: iconColor)),
      Text(label, style: const TextStyle(fontFamily: "Poppins", fontSize: 12,
          color: AppColors.textSecondary), textAlign: TextAlign.center),
    ]),
  );
}