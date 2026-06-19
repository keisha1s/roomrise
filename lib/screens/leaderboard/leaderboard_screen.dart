import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/local_streak_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _loading = true;
  String _chartMode = "week";

  int _localStreak = 0;
  int _localBest = 0;
  int _totalUsage = 0;
  int _totalCoinsEver = 0;
  Map<String, int> _last7Days = {};
  Map<int, int> _monthlyUsage = {};

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);

    final localStreak = await LocalStreakService.getCurrentStreak();
    final localBest = await LocalStreakService.getBestStreak();
    final usage = await LocalStreakService.getTotalUsageCount();
    final last7 = await LocalStreakService.getLast7DaysUsage();

    final sessions = await LocalStreakService.getAllSessions();
    int totalCoins = 0;
    for (final s in sessions) {
      totalCoins += (s['coinsEarned'] as int? ?? 0);
    }

    final counts = await LocalStreakService.getAllCounts();
    final currentYear = DateTime.now().year;
    final monthly = <int, int>{};
    for (int m = 1; m <= 12; m++) {
      monthly[m] = 0;
    }
    for (final entry in counts.entries) {
      final date = DateTime.parse(entry.key);
      if (date.year == currentYear) {
        monthly[date.month] = (monthly[date.month] ?? 0) + entry.value;
      }
    }

    if (!mounted) return;
    setState(() {
      _localStreak = localStreak;
      _localBest = localBest;
      _totalUsage = usage;
      _totalCoinsEver = totalCoins;
      _last7Days = last7;
      _monthlyUsage = monthly;
      _loading = false;
    });
  }

  String _dayLabel(String dateKey) {
    final date = DateTime.parse(dateKey);
    const labels = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    return labels[date.weekday - 1];
  }

  String _monthLabel(int m) {
    const labels = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
    return labels[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text("Statistik"), backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final currentMonth = DateTime.now().month;
    final maxUsage = _chartMode == "week"
        ? (_last7Days.values.isEmpty ? 1 : _last7Days.values.reduce((a, b) => a > b ? a : b).clamp(1, 999))
        : (_monthlyUsage.values.isEmpty ? 1 : _monthlyUsage.values.reduce((a, b) => a > b ? a : b).clamp(1, 999));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Statistik"), backgroundColor: Colors.white, elevation: 0,
          bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(children: [
              Expanded(child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  value: "$_localStreak", label: "Streak\nSekarang",
                  color: const Color(0xFFFF8C42))),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(
                  icon: Icons.emoji_events_rounded,
                  value: "$_localBest", label: "Streak\nTerbaik",
                  color: AppColors.accent)),
            ]).animate().fadeIn(),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _StatCard(
                  icon: Icons.touch_app_rounded,
                  value: "$_totalUsage", label: "Total\nPemakaian",
                  color: AppColors.primary)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(
                  icon: Icons.monetization_on_rounded,
                  value: "$_totalCoinsEver", label: "Total Koin\nDikumpulkan",
                  color: const Color(0xFFFFD166))),
            ]).animate(delay: 100.ms).fadeIn(),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1B3A1F), Color(0xFF2E7D32)]),
                borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(_chartMode == "week" ? "Aktivitas 7 Hari Terakhir" : "Aktivitas Bulanan ${DateTime.now().year}",
                      style: const TextStyle(fontFamily: "Poppins", fontSize: 14,
                          fontWeight: FontWeight.w700, color: Colors.white))),
                  Row(children: [
                    _ToggleBtn(label: "Minggu", active: _chartMode == "week",
                        onTap: () => setState(() => _chartMode = "week")),
                    const SizedBox(width: 6),
                    _ToggleBtn(label: "Bulan", active: _chartMode == "month",
                        onTap: () => setState(() => _chartMode = "month")),
                  ]),
                ]),
                const SizedBox(height: 20),
                if (_chartMode == "week")
                  SizedBox(
                    height: 130,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: _last7Days.entries.map((e) {
                        final count = e.value;
                        final barHeight = count == 0 ? 4.0 : (count / maxUsage * 90).clamp(8.0, 90.0);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (count > 0)
                                  Text("$count", style: const TextStyle(fontFamily: "Poppins",
                                      fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Container(
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: count > 0 ? const Color(0xFFFFD166) : Colors.white24,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  ),
                                ).animate().scaleY(begin: 0, end: 1, duration: 500.ms, curve: Curves.easeOut),
                                const SizedBox(height: 8),
                                Text(_dayLabel(e.key),
                                    style: const TextStyle(fontFamily: "Poppins",
                                        fontSize: 10, color: Colors.white70)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  )
                else
                  SizedBox(
                    height: 130,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(12, (i) {
                          final month = i + 1;
                          final count = _monthlyUsage[month] ?? 0;
                          final isCurrent = month == currentMonth;
                          final barHeight = count == 0 ? 4.0 : (count / maxUsage * 90).clamp(8.0, 90.0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (count > 0)
                                  Text("$count", style: const TextStyle(fontFamily: "Poppins",
                                      fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Container(
                                  width: 22,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: isCurrent
                                        ? const Color(0xFFFFD166)
                                        : count > 0 ? Colors.white70 : Colors.white24,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  ),
                                ).animate().scaleY(begin: 0, end: 1, duration: 500.ms, curve: Curves.easeOut),
                                const SizedBox(height: 8),
                                Text(_monthLabel(month),
                                    style: TextStyle(fontFamily: "Poppins",
                                        fontSize: 9, color: isCurrent ? Colors.white : Colors.white60,
                                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400)),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _MiniStat(icon: Icons.show_chart_rounded,
                      value: _chartMode == "week"
                          ? "${_last7Days.values.fold<int>(0, (s, v) => s + v)}"
                          : "${_monthlyUsage.values.fold<int>(0, (s, v) => s + v)}",
                      label: _chartMode == "week" ? "Total\n7 Hari" : "Total\nTahun Ini"),
                  _MiniStat(icon: Icons.calendar_today_rounded,
                      value: _chartMode == "week"
                          ? "${_last7Days.values.where((v) => v > 0).length}/7"
                          : "${_monthlyUsage.values.where((v) => v > 0).length}/12",
                      label: _chartMode == "week" ? "Hari\nAktif" : "Bulan\nAktif"),
                ]),
              ]),
            ).animate(delay: 150.ms).fadeIn(),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.insights_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  const Text("Insight Kamu", style: TextStyle(fontFamily: "Poppins",
                      fontSize: 14, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                Text(_buildInsightText(),
                    style: const TextStyle(fontFamily: "Poppins", fontSize: 12,
                        color: AppColors.textSecondary, height: 1.5)),
              ]),
            ).animate(delay: 200.ms).fadeIn(),
          ],
        ),
      ),
    );
  }

  String _buildInsightText() {
    if (_totalUsage == 0) {
      return "Kamu belum pernah pakai fitur AI scan. Yuk mulai quest pertamamu hari ini!";
    }
    if (_localStreak == 0) {
      return "Streak kamu sedang putus, tapi total kamu sudah pakai AI scan $_totalUsage kali dan terkumpul $_totalCoinsEver koin. Yuk mulai lagi hari ini!";
    }
    return "Kerja bagus! Streak kamu sekarang $_localStreak hari, dengan total $_totalUsage kali pemakaian dan $_totalCoinsEver koin terkumpul. Streak terbaikmu adalah $_localBest hari, terus pertahankan!";
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon; final String value, label; final Color color;
  const _StatCard({required this.icon, required this.value, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
    child: Column(children: [
      Icon(icon, color: color, size: 28),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(fontFamily: "Poppins", fontSize: 22,
          fontWeight: FontWeight.w700, color: color)),
      Text(label, style: const TextStyle(fontFamily: "Poppins", fontSize: 11,
          color: AppColors.textSecondary), textAlign: TextAlign.center),
    ]),
  );
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _MiniStat({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: Colors.white70, size: 18),
    const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontFamily: "Poppins", fontSize: 14,
        fontWeight: FontWeight.w700, color: Colors.white)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(fontFamily: "Poppins", fontSize: 9,
        color: Colors.white70), textAlign: TextAlign.center),
  ]);
}

class _ToggleBtn extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _ToggleBtn({required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontFamily: "Poppins", fontSize: 11,
          fontWeight: FontWeight.w600,
          color: active ? const Color(0xFF1B3A1F) : Colors.white70)),
    ),
  );
}