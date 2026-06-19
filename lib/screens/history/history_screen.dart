import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../services/local_streak_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final sessions = await LocalStreakService.getAllSessions();
    setState(() {
      _sessions = sessions;
      _loading = false;
    });
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Riwayat?",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        content: const Text("Foto before/after sesi ini akan dihapus permanen.",
            style: TextStyle(fontFamily: "Poppins", fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal", style: TextStyle(fontFamily: "Poppins"))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text("Hapus", style: TextStyle(fontFamily: "Poppins", color: Colors.white))),
        ],
      ),
    );
    if (confirm == true) {
      await LocalStreakService.deleteSession(id);
      _load();
    }
  }

  // Helper untuk render mood sebagai emoji + label
  Map<String, dynamic> _moodInfo(int? moodValue) {
    switch (moodValue) {
      case 1: return {"emoji": "😢", "label": "Sangat Buruk", "color": const Color(0xFFEF4444)};
      case 2: return {"emoji": "😕", "label": "Buruk", "color": const Color(0xFFF97316)};
      case 3: return {"emoji": "😐", "label": "Biasa", "color": const Color(0xFFEAB308)};
      case 4: return {"emoji": "🙂", "label": "Baik", "color": const Color(0xFF22C55E)};
      case 5: return {"emoji": "😄", "label": "Sangat Baik", "color": const Color(0xFF4CB8B8)};
      default: return {"emoji": "❓", "label": "Tidak diketahui", "color": AppColors.textSecondary};
    }
  }

  void _showDetail(Map<String, dynamic> session) {
    final beforePath = session['beforePath'] as String;
    final afterPath = session['afterPath'] as String;
    final beforeCount = session['beforeCount'] ?? 0;
    final afterCount = session['afterCount'] ?? 0;
    final improvement = session['improvement'] ?? 0;
    final coins = session['coinsEarned'] ?? 0;
    final moodBefore = session['moodBefore'] as int?;
    final moodAfter = session['moodAfter'] as int?;
    final timestamp = DateTime.parse(session['timestamp'] as String);
    final dateStr = DateFormat('d MMMM yyyy, HH:mm').format(timestamp);

    final moodBeforeInfo = _moodInfo(moodBefore);
    final moodAfterInfo = _moodInfo(moodAfter);

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(dateStr,
                  style: const TextStyle(fontFamily: "Poppins", fontSize: 14,
                      fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Column(children: [
                  const Text("Before", style: TextStyle(fontFamily: "Poppins",
                      fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: File(beforePath).existsSync()
                        ? Image.file(File(beforePath), height: 140,
                            width: double.infinity, fit: BoxFit.cover)
                        : Container(height: 140, color: AppColors.lightGray,
                            child: const Icon(Icons.broken_image_rounded)),
                  ),
                  const SizedBox(height: 6),
                  Text("Terdeteksi: $beforeCount",
                      style: const TextStyle(fontFamily: "Poppins",
                          fontSize: 12, color: AppColors.error)),
                  const SizedBox(height: 4),
                  if (moodBefore != null)
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(moodBeforeInfo["emoji"] as String, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 4),
                      Text(moodBeforeInfo["label"] as String,
                          style: TextStyle(fontFamily: "Poppins", fontSize: 10,
                              color: moodBeforeInfo["color"] as Color, fontWeight: FontWeight.w600)),
                    ]),
                ])),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Column(children: [
                  const Text("After", style: TextStyle(fontFamily: "Poppins",
                      fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: File(afterPath).existsSync()
                        ? Image.file(File(afterPath), height: 140,
                            width: double.infinity, fit: BoxFit.cover)
                        : Container(height: 140, color: AppColors.lightGray,
                            child: const Icon(Icons.broken_image_rounded)),
                  ),
                  const SizedBox(height: 6),
                  Text("Terdeteksi: $afterCount",
                      style: const TextStyle(fontFamily: "Poppins",
                          fontSize: 12, color: AppColors.success)),
                  const SizedBox(height: 4),
                  if (moodAfter != null)
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(moodAfterInfo["emoji"] as String, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 4),
                      Text(moodAfterInfo["label"] as String,
                          style: TextStyle(fontFamily: "Poppins", fontSize: 10,
                              color: moodAfterInfo["color"] as Color, fontWeight: FontWeight.w600)),
                    ]),
                ])),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  Column(children: [
                    const Icon(Icons.trending_up_rounded, color: AppColors.primary, size: 20),
                    Text("$improvement%", style: const TextStyle(fontFamily: "Poppins",
                        fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
                    const Text("Improvement", style: TextStyle(fontFamily: "Poppins", fontSize: 10)),
                  ]),
                  Column(children: [
                    const Icon(Icons.monetization_on_rounded, color: AppColors.accent, size: 20),
                    Text("+$coins", style: const TextStyle(fontFamily: "Poppins",
                        fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.accent)),
                    const Text("Koin", style: TextStyle(fontFamily: "Poppins", fontSize: 10)),
                  ]),
                  if (moodBefore != null && moodAfter != null)
                    Column(children: [
                      Icon(
                          moodAfter > moodBefore
                              ? Icons.trending_up_rounded
                              : moodAfter < moodBefore
                                  ? Icons.trending_down_rounded
                                  : Icons.trending_flat_rounded,
                          color: moodAfter > moodBefore
                              ? AppColors.success
                              : moodAfter < moodBefore
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                          size: 20),
                      Text(
                          moodAfter > moodBefore ? "Naik" : moodAfter < moodBefore ? "Turun" : "Sama",
                          style: const TextStyle(fontFamily: "Poppins",
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      const Text("Mood", style: TextStyle(fontFamily: "Poppins", fontSize: 10)),
                    ]),
                ]),
              ),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text("Tutup", style: TextStyle(fontFamily: "Poppins", color: Colors.white)),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: const Text("Riwayat"), backgroundColor: Colors.white, elevation: 0,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _sessions.isEmpty
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.history_rounded, size: 64, color: AppColors.lightGray),
                const SizedBox(height: 16),
                const Text("Belum ada riwayat",
                    style: TextStyle(fontFamily: "Poppins", color: AppColors.textSecondary, fontSize: 15)),
                const SizedBox(height: 8),
                const Text("Riwayat foto before/after akan muncul di sini",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "Poppins", color: AppColors.textSecondary, fontSize: 13)),
              ]))
            : RefreshIndicator(
                onRefresh: _load, color: AppColors.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _sessions.length,
                  itemBuilder: (ctx, i) {
                    final s = _sessions[i];
                    final beforePath = s['beforePath'] as String;
                    final afterPath = s['afterPath'] as String;
                    final improvement = s['improvement'] ?? 0;
                    final moodBefore = s['moodBefore'] as int?;
                    final moodAfter = s['moodAfter'] as int?;
                    final timestamp = DateTime.parse(s['timestamp'] as String);
                    final dateStr = DateFormat('d MMM yyyy, HH:mm').format(timestamp);

                    final moodBeforeInfo = _moodInfo(moodBefore);
                    final moodAfterInfo = _moodInfo(moodAfter);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                      child: GestureDetector(
                        onTap: () => _showDetail(s),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Stack(children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: File(beforePath).existsSync()
                                    ? Image.file(File(beforePath), height: 90, fit: BoxFit.cover, width: double.infinity)
                                    : Container(height: 90, color: AppColors.lightGray),
                              ),
                              if (moodBefore != null)
                                Positioned(top: 4, left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        shape: BoxShape.circle),
                                    child: Text(moodBeforeInfo["emoji"] as String,
                                        style: const TextStyle(fontSize: 12)))),
                            ])),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
                            const SizedBox(width: 6),
                            Expanded(child: Stack(children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: File(afterPath).existsSync()
                                    ? Image.file(File(afterPath), height: 90, fit: BoxFit.cover, width: double.infinity)
                                    : Container(height: 90, color: AppColors.lightGray),
                              ),
                              if (moodAfter != null)
                                Positioned(top: 4, left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        shape: BoxShape.circle),
                                    child: Text(moodAfterInfo["emoji"] as String,
                                        style: const TextStyle(fontSize: 12)))),
                            ])),
                          ]),
                          const SizedBox(height: 10),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text(dateStr, style: const TextStyle(fontFamily: "Poppins",
                                fontSize: 12, color: AppColors.textSecondary)),
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text("$improvement%", style: const TextStyle(fontFamily: "Poppins",
                                    fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success))),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => _delete(s['id'] as String),
                                child: const Icon(Icons.delete_outline_rounded,
                                    size: 18, color: AppColors.error)),
                            ]),
                          ]),
                        ]),
                      ),
                    ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideY(begin: 0.1);
                  },
                ),
              ),
  );
}