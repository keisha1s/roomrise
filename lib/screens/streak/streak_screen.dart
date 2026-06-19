import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/local_streak_service.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});
  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  int _localStreak = 0;
  int _localBest = 0;
  int _localTotal = 0;
  Map<String, int> _counts = {};

  DateTime _viewedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final d = await ApiService.getStreak();
      final localStreak = await LocalStreakService.getCurrentStreak();
      final localBest = await LocalStreakService.getBestStreak();
      final localTotal = await LocalStreakService.getTotalDays();
      final counts = await LocalStreakService.getAllCounts();
      setState(() {
        _data = d;
        _localStreak = localStreak;
        _localBest = localBest;
        _localTotal = localTotal;
        _counts = counts;
        _loading = false;
      });
    } catch (_) {
      final localStreak = await LocalStreakService.getCurrentStreak();
      final localBest = await LocalStreakService.getBestStreak();
      final localTotal = await LocalStreakService.getTotalDays();
      final counts = await LocalStreakService.getAllCounts();
      setState(() {
        _localStreak = localStreak;
        _localBest = localBest;
        _localTotal = localTotal;
        _counts = counts;
        _loading = false;
      });
    }
  }

  void _prevMonth() {
    setState(() {
      _viewedMonth = DateTime(_viewedMonth.year, _viewedMonth.month - 1);
    });
  }

  void _nextMonth() {
    final now = DateTime.now();
    final next = DateTime(_viewedMonth.year, _viewedMonth.month + 1);
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => _viewedMonth = next);
  }

  String _fmt(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  String _monthName(int m) {
    const names = ["", "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"];
    return names[m];
  }

  Future<void> _showDayDetail(DateTime date, int count) async {
    final times = count > 0 ? await LocalStreakService.getUsageTimesForDate(date) : <String>[];
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("${date.day} ${_monthName(date.month)} ${date.year}",
            style: const TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600, fontSize: 16)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                    color: count > 0 ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(
                    count > 0 ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: count > 0 ? AppColors.success : AppColors.error, size: 28)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(count > 0 ? "Pakai AI Scan" : "Belum pakai AI scan",
                    style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600, fontSize: 14,
                        color: count > 0 ? AppColors.success : AppColors.error)),
                const SizedBox(height: 4),
                Text(count > 0 ? "Dipakai $count kali hari ini" : "Tidak ada aktivitas",
                    style: const TextStyle(fontFamily: "Poppins", fontSize: 12, color: AppColors.textSecondary)),
              ])),
            ]),
            if (times.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text("Jam Pemakaian:",
                  style: TextStyle(fontFamily: "Poppins", fontSize: 12, fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: times.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.access_time_rounded, size: 12, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(t, style: const TextStyle(fontFamily: "Poppins", fontSize: 12,
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
                ]),
              )).toList()),
            ],
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup", style: TextStyle(fontFamily: "Poppins", color: AppColors.primary))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final streak = _localStreak;
    final best = _localBest > 0
        ? _localBest
        : (_data?["best_streak"] ?? _data?["longest_streak"] ?? 0);
    final total = _localTotal;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Streak"), backgroundColor: Colors.white, elevation: 0,
          bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(onRefresh: _load, color: AppColors.primary,
              child: ListView(padding: const EdgeInsets.all(24), children: [
                Container(
                  width: double.infinity, padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFF8C42), Color(0xFFFFD166)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(24)),
                  child: Column(children: [
                    Icon(Icons.local_fire_department_rounded,
                        size: 72, color: Colors.white)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(begin: const Offset(1,1), end: const Offset(1.1,1.1),
                            duration: const Duration(milliseconds: 800)),
                    const SizedBox(height: 12),
                    Text("$streak Hari",
                        style: const TextStyle(fontFamily: "Poppins", fontSize: 48, fontWeight: FontWeight.w700, color: Colors.white)),
                    const Text("Streak Saat Ini",
                        style: TextStyle(fontFamily: "Poppins", fontSize: 16, color: Colors.white70)),
                    if (streak == 0) ...[
                      const SizedBox(height: 8),
                      const Text("Selesaikan quest hari ini untuk mulai streak!",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.white60)),
                    ],
                  ]),
                ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: _Card(value: "$best", label: "Streak Terbaik",
                      icon: Icons.emoji_events_rounded, color: AppColors.accent)),
                  const SizedBox(width: 12),
                  Expanded(child: _Card(value: "$total", label: "Total Hari",
                      icon: Icons.calendar_today_rounded, color: AppColors.primary)),
                ]).animate(delay: const Duration(milliseconds: 200)).fadeIn().slideY(begin: 0.3),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      GestureDetector(
                        onTap: _prevMonth,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.chevron_left_rounded,
                              color: AppColors.primary, size: 22))),
                      Text("${_monthName(_viewedMonth.month)} ${_viewedMonth.year}",
                          style: const TextStyle(fontFamily: "Poppins",
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      GestureDetector(
                        onTap: _nextMonth,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.chevron_right_rounded,
                              color: AppColors.primary, size: 22))),
                    ]),
                    const SizedBox(height: 16),
                    _buildCalendarGrid(),
                    const SizedBox(height: 12),
                    Row(children: [
                      Container(width: 10, height: 10,
                          decoration: const BoxDecoration(
                              color: AppColors.success, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      const Text("Sudah pakai AI scan",
                          style: TextStyle(fontFamily: "Poppins",
                              fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(width: 16),
                      Container(width: 10, height: 10,
                          decoration: const BoxDecoration(
                              color: AppColors.error, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      const Text("Belum pakai",
                          style: TextStyle(fontFamily: "Poppins",
                              fontSize: 11, color: AppColors.textSecondary)),
                    ]),
                    const SizedBox(height: 8),
                    const Text("Tap tanggal untuk lihat detail & jam pemakaian",
                        style: TextStyle(fontFamily: "Poppins",
                            fontSize: 10, color: AppColors.textSecondary, fontStyle: FontStyle.italic)),
                  ]),
                ).animate(delay: const Duration(milliseconds: 300)).fadeIn(),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Tips Mempertahankan Streak",
                        style: TextStyle(fontFamily: "Poppins", fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    ...["Selesaikan minimal 1 quest setiap hari",
                        "Aktifkan notifikasi pengingat harian",
                        "Mulai dari tugas yang paling mudah",
                        "Rayakan pencapaian kecilmu!"]
                        .map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t, style: const TextStyle(
                                fontFamily: "Poppins", fontSize: 13, color: AppColors.textSecondary))),
                          ]))),
                  ]),
                ).animate(delay: const Duration(milliseconds: 400)).fadeIn(),
              ])),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_viewedMonth.year, _viewedMonth.month, 1);
    final daysInMonth = DateTime(_viewedMonth.year, _viewedMonth.month + 1, 0).day;
    final leadingEmpty = firstDayOfMonth.weekday - 1;

    final dayLabels = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    final today = DateTime.now();

    final cells = <Widget>[];
    for (int i = 0; i < leadingEmpty; i++) {
      cells.add(const SizedBox());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_viewedMonth.year, _viewedMonth.month, day);
      final count = _counts[_fmt(date)] ?? 0;
      final isDone = count > 0;
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final isFuture = date.isAfter(DateTime(today.year, today.month, today.day));

      cells.add(GestureDetector(
        onTap: isFuture ? null : () => _showDayDetail(date, count),
        child: Container(
          decoration: BoxDecoration(
            color: isFuture
                ? Colors.transparent
                : isDone
                    ? AppColors.success.withValues(alpha: 0.15)
                    : AppColors.error.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
          ),
          child: Stack(children: [
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text("$day",
                    style: TextStyle(fontFamily: "Poppins", fontSize: 12,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                        color: isFuture
                            ? AppColors.textSecondary.withValues(alpha: 0.4)
                            : AppColors.textPrimary)),
                if (!isFuture)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? AppColors.success : AppColors.error)),
              ]),
            ),
            if (count > 1)
              Positioned(
                top: 1, right: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text("$count",
                      style: const TextStyle(fontFamily: "Poppins", fontSize: 8,
                          fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
          ]),
        ),
      ));
    }

    return Column(children: [
      Row(
        children: dayLabels.map((d) => Expanded(
            child: Center(child: Text(d,
                style: const TextStyle(fontFamily: "Poppins", fontSize: 11,
                    color: AppColors.textSecondary, fontWeight: FontWeight.w600))))).toList(),
      ),
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1,
        children: cells,
      ),
    ]);
  }
}

class _Card extends StatelessWidget {
  final String value, label; final IconData icon; final Color color;
  const _Card({required this.value, required this.label, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
    child: Column(children: [
      Icon(icon, color: color, size: 28), const SizedBox(height: 8),
      Text(value, style: TextStyle(fontFamily: "Poppins", fontSize: 24, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: const TextStyle(fontFamily: "Poppins", fontSize: 12, color: AppColors.textSecondary),
          textAlign: TextAlign.center),
    ]),
  );
}