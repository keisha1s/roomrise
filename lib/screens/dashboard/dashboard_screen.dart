import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/local_streak_service.dart';
import '../../widgets/house_mascot.dart';
import '../profile/profile_screen.dart';
import '../quest/quest_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../streak/streak_screen.dart';
import '../reward/reward_screen.dart';
import '../history/history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  UserModel? _user;
  bool _loading = true;
  int _localStreak = 0;
  int _localBest = 0;
  int _localCoins = 0;
  int _xp = 0;
  int _totalUsage = 0;
  int _activeThisMonth = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final localStreak = await LocalStreakService.getCurrentStreak();
    final localBest = await LocalStreakService.getBestStreak();
    final localCoins = await LocalStreakService.getTotalCoins();
    final xp = await LocalStreakService.getCompanionXp();
    final totalUsage = await LocalStreakService.getTotalUsageCount();
    final activeThisMonth = await LocalStreakService.getActiveCountInMonth(DateTime.now());

    try {
      final p = await ApiService.getProfile();
      setState(() {
        _user = UserModel.fromJson(p);
        _localStreak = localStreak;
        _localBest = localBest;
        _localCoins = localCoins;
        _xp = xp;
        _totalUsage = totalUsage;
        _activeThisMonth = activeThisMonth;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _localStreak = localStreak;
        _localBest = localBest;
        _localCoins = localCoins;
        _xp = xp;
        _totalUsage = totalUsage;
        _activeThisMonth = activeThisMonth;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayStreak = _localStreak;
    final level = (_xp ~/ 100) + 1;
    final xpInLevel = _xp % 100;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load, color: AppColors.primary,
              child: CustomScrollView(slivers: [
                SliverAppBar(
                  expandedHeight: 180, floating: false, pinned: true,
                  backgroundColor: AppColors.primary,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, color: Colors.white, size: 20)),
                      onPressed: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const ProfileScreen()));
                        _load();
                      },
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6FCF97), AppColors.primary],
                          begin: Alignment.topLeft, end: Alignment.bottomRight)),
                      child: SafeArea(child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(children: [
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Halo, ${_user?.username ?? "User"}!",
                                  style: const TextStyle(fontFamily: "Poppins",
                                      fontSize: 22, fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                              const SizedBox(height: 4),
                              const Text("Ayo mulai decluttering hari ini!",
                                  style: TextStyle(fontFamily: "Poppins",
                                      fontSize: 13, color: Colors.white70)),
                              const SizedBox(height: 12),
                              Row(children: [
                                GestureDetector(
                                  onTap: () async {
                                    await Navigator.push(context,
                                        MaterialPageRoute(builder: (_) => const StreakScreen()));
                                    _load();
                                  },
                                  child: _Chip(
                                      icon: Icons.local_fire_department_rounded,
                                      label: "$displayStreak Streak",
                                      color: const Color(0xFFFF8C42))),
                                const SizedBox(width: 8),
                                _Chip(
                                    icon: Icons.monetization_on_rounded,
                                    label: "$_localCoins Koin",
                                    color: AppColors.accent),
                              ]),
                            ],
                          )),
                          HouseMascot(size: 90),
                        ]),
                      )),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(delegate: SliverChildListDelegate([

                    // Level/XP REAL-TIME dari local storage
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text("Level $level",
                              style: const TextStyle(fontFamily: "Poppins",
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          Text("$xpInLevel/100 XP",
                              style: const TextStyle(fontFamily: "Poppins",
                                  fontSize: 12, color: AppColors.textSecondary)),
                        ]),
                        const SizedBox(height: 8),
                        LinearPercentIndicator(
                          lineHeight: 12,
                          percent: xpInLevel / 100,
                          progressColor: AppColors.primary,
                          backgroundColor: AppColors.lightGray,
                          barRadius: const Radius.circular(8),
                          padding: EdgeInsets.zero),
                      ]),
                    ).animate().fadeIn().slideY(begin: 0.2),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const QuestScreen()));
                        _load();
                      },
                      child: Container(
                        width: double.infinity, padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF4CB8B8), Color(0xFF2E8B57)]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 12, offset: const Offset(0, 4))]),
                        child: Row(children: [
                          Container(
                            width: 52, height: 52,
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14)),
                            child: const Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 34)),
                          const SizedBox(width: 16),
                          const Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text("Start Daily Quest", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 18,
                                fontWeight: FontWeight.w700, color: Colors.white)),
                            Text("Scan ruanganmu & kumpulkan XP!", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 12,
                                color: Colors.white70)),
                          ])),
                          const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 24),
                        ]),
                      ),
                    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.3),
                    const SizedBox(height: 16),

                    Row(children: [
                      Expanded(child: GestureDetector(
                        onTap: () async {
                          await Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const StreakScreen()));
                          _load();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: displayStreak > 0
                                ? const Color(0xFFFFF3E0) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: displayStreak > 0
                                    ? const Color(0xFFFF8C42).withValues(alpha: 0.3)
                                    : AppColors.lightGray),
                            boxShadow: [BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8)]),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Icon(Icons.local_fire_department_rounded, size: 32,
                                color: displayStreak > 0
                                    ? const Color(0xFFFF8C42) : AppColors.lightGray),
                            const SizedBox(height: 8),
                            Text("$displayStreak", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: displayStreak > 0
                                    ? const Color(0xFFFF8C42)
                                    : AppColors.textSecondary)),
                            const Text("Hari Streak", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 11,
                                color: AppColors.textSecondary)),
                          ]),
                        ),
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: GestureDetector(
                        onTap: () async {
                          await Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const RewardScreen()));
                          _load();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.3)),
                            boxShadow: [BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8)]),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Icon(Icons.monetization_on_rounded,
                                size: 32, color: AppColors.accent),
                            const SizedBox(height: 8),
                            Text("$_localCoins", style: const TextStyle(
                                fontFamily: "Poppins", fontSize: 28,
                                fontWeight: FontWeight.w700, color: AppColors.accent)),
                            const Text("Total Koin", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 11,
                                color: AppColors.textSecondary)),
                          ]),
                        ),
                      )),
                    ]).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const HistoryScreen())),
                      child: Container(
                        width: double.infinity, padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.lightGray),
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8)]),
                        child: Row(children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.history_rounded,
                                color: AppColors.primary, size: 24)),
                          const SizedBox(width: 14),
                          const Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text("Riwayat Before & After", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 14,
                                fontWeight: FontWeight.w600)),
                            Text("Lihat semua hasil decluttering kamu", style: TextStyle(
                                fontFamily: "Poppins", fontSize: 11,
                                color: AppColors.textSecondary)),
                          ])),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.textSecondary),
                        ]),
                      ),
                    ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.3),
                    const SizedBox(height: 16),

                    // Ganti "Top Leaderboard" jadi ringkasan progress pribadi
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text("Progress Kamu", style: TextStyle(
                          fontFamily: "Poppins", fontSize: 16,
                          fontWeight: FontWeight.w600)),
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
                        child: const Text("Lihat Detail", style: TextStyle(
                            fontFamily: "Poppins", fontSize: 13,
                            color: AppColors.primary))),
                    ]),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF1B3A1F), Color(0xFF2E7D32)]),
                        borderRadius: BorderRadius.circular(20)),
                      child: Row(children: [
                        Expanded(child: _ProgressMini(
                            icon: Icons.local_fire_department_rounded,
                            value: "$displayStreak",
                            label: "Streak\nSekarang")),
                        Container(width: 1, height: 50, color: Colors.white24),
                        Expanded(child: _ProgressMini(
                            icon: Icons.emoji_events_rounded,
                            value: "$_localBest",
                            label: "Streak\nTerbaik")),
                        Container(width: 1, height: 50, color: Colors.white24),
                        Expanded(child: _ProgressMini(
                            icon: Icons.touch_app_rounded,
                            value: "$_totalUsage",
                            label: "Total\nPemakaian")),
                        Container(width: 1, height: 50, color: Colors.white24),
                        Expanded(child: _ProgressMini(
                            icon: Icons.calendar_month_rounded,
                            value: "$_activeThisMonth",
                            label: "Hari Aktif\nBulan Ini")),
                      ]),
                    ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3),
                    const SizedBox(height: 32),
                  ])),
                ),
              ]),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const RewardScreen()));
          _load();
        },
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.card_giftcard_rounded, color: Colors.white),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Chip({required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: Colors.white),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(
          fontFamily: "Poppins", fontSize: 12,
          color: Colors.white, fontWeight: FontWeight.w500)),
    ]),
  );
}

class _ProgressMini extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _ProgressMini({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: const Color(0xFFFFD166), size: 22),
    const SizedBox(height: 6),
    Text(value, style: const TextStyle(fontFamily: "Poppins", fontSize: 16,
        fontWeight: FontWeight.w700, color: Colors.white)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(fontFamily: "Poppins", fontSize: 9,
        color: Colors.white70), textAlign: TextAlign.center),
  ]);
}