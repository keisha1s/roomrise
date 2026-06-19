import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/local_streak_service.dart';
import 'ai_scanner_screen.dart';
import 'mood_check_screen.dart';
import 'mental_break_screen.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});
  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  Map<String, dynamic>? _session;
  List<dynamic> _steps = [];
  bool _loading = true;
  String? _error;
  int? _moodBefore;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final session = await ApiService.startQuest();
      final sessionId = session["session_id"]?.toString() ?? session["id"]?.toString() ?? "";
      List<dynamic> steps = [];
      if (sessionId.isNotEmpty) {
        try { steps = await ApiService.getQuestSteps(sessionId); } catch (_) {}
      }
      setState(() { _session = session; _steps = steps; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _completeStep(dynamic step) async {
    final sessionId = _session?["session_id"]?.toString() ?? _session?["id"]?.toString() ?? "";
    final stepId = step["id"]?.toString() ?? step["step_id"]?.toString() ?? "";
    if (sessionId.isEmpty || stepId.isEmpty) return;
    try {
      await ApiService.completeStep(sessionId, stepId);
      _load();
    } catch (_) {}
  }

  void _startQuestFlow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: MoodCheckScreen(
          type: MoodType.before,
          onSubmit: (mood) {
            Navigator.pop(context);
            setState(() => _moodBefore = mood);
            if (mood == 1) {
              _showDecisionBridge();
            } else {
              _openScanner();
            }
          },
        ),
      ),
    );
  }

  void _showDecisionBridge() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: DecisionBridgeScreen(
          onContinue: () { Navigator.pop(context); _openScanner(); },
          onBreak: () { Navigator.pop(context); _showMentalBreak(); },
        ),
      ),
    );
  }

  void _showMentalBreak() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height,
        child: MentalBreakScreen(
          onDone: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Streak kamu aman hari ini! Semangat besok ya!"),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating));
          },
        ),
      ),
    );
  }

  Future<void> _openScanner() async {
    final sessionIdRaw = _session?["session_id"] ?? _session?["id"] ?? 0;
    final sessionId = sessionIdRaw is int
        ? sessionIdRaw
        : int.tryParse(sessionIdRaw.toString()) ?? 0;

    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => AiScannerScreen(
          sessionId: sessionId,
          moodBefore: _moodBefore,
        )));

    if (ok == true) {
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        backgroundColor: Colors.transparent,
        builder: (_) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: MoodCheckScreen(
            type: MoodType.after,
            onSubmit: (mood) async {
              Navigator.pop(context);
              await LocalStreakService.updateLastSessionMoodAfter(mood);

              final diff = mood - (_moodBefore ?? 3);
              String msg = "Quest selesai!";
              if (diff > 0) msg = "Mood kamu meningkat! Beres-beres ternyata menyenangkan!";
              else if (diff == 0) msg = "Quest selesai! Terus konsisten ya!";

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating));
              _load();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _steps.where((s) => s["is_done"] == true || s["completed"] == true).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Daily Quest",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                  const SizedBox(height: 12),
                  const Text("Gagal memuat quest",
                      style: TextStyle(fontFamily: "Poppins", fontSize: 16)),
                  const SizedBox(height: 8),
                  ElevatedButton(onPressed: _load, child: const Text("Coba Lagi")),
                ]))
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF6FCF97), AppColors.primary]),
                        borderRadius: BorderRadius.circular(20)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text("$done / ${_steps.length} Step Selesai",
                            style: const TextStyle(fontFamily: "Poppins",
                                fontSize: 18, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _steps.isEmpty ? 0 : done / _steps.length,
                            backgroundColor: Colors.white30,
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 10)),
                      ]),
                    ).animate().fadeIn(),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: _startQuestFlow,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF1B3A1F), Color(0xFF2E7D32)]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10)]),
                        child: Row(children: [
                          Container(
                            width: 52, height: 52,
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14)),
                            child: const Icon(Icons.camera_alt_rounded,
                                color: Colors.white, size: 28)),
                          const SizedBox(width: 16),
                          const Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text("Mulai AI Room Scanner",
                                style: TextStyle(fontFamily: "Poppins",
                                    fontSize: 16, fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            Text("Tap untuk scan ruanganmu",
                                style: TextStyle(fontFamily: "Poppins",
                                    fontSize: 12, color: Colors.white60)),
                          ])),
                          const Icon(Icons.arrow_forward_ios_rounded,
                              color: Colors.white38, size: 16),
                        ]),
                      ),
                    ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.2),
                    const SizedBox(height: 16),

                    if (_steps.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.assignment_outlined,
                              size: 64, color: AppColors.lightGray),
                          const SizedBox(height: 16),
                          const Text("Tekan tombol di atas untuk mulai!",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontFamily: "Poppins",
                                  fontSize: 14,
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _startQuestFlow,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            icon: const Icon(Icons.play_arrow_rounded,
                                color: Colors.white),
                            label: const Text("Mulai Quest",
                                style: TextStyle(fontFamily: "Poppins",
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600))),
                        ])),

                    ..._steps.asMap().entries.map((e) {
                      final s = e.value;
                      final isDone = s["is_done"] == true || s["completed"] == true;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.success.withValues(alpha: 0.05)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: isDone
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : AppColors.lightGray),
                            boxShadow: [BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8)]),
                          child: Row(children: [
                            GestureDetector(
                              onTap: isDone ? null : () => _completeStep(s),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColors.success.withValues(alpha: 0.1)
                                      : AppColors.secondary,
                                  borderRadius: BorderRadius.circular(12)),
                                child: Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked,
                                    color: isDone
                                        ? AppColors.success
                                        : AppColors.primary,
                                    size: 26))),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(s["instruction"] ?? s["title"] ?? s["name"] ?? "Step ${e.key + 1}",
                                  style: TextStyle(fontFamily: "Poppins",
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: isDone
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary)),
                              Row(children: [
                                const Icon(Icons.bolt_rounded,
                                    size: 14, color: AppColors.accent),
                                Text("+${s["xp"] ?? 10} XP",
                                    style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 12,
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.w600)),
                              ]),
                            ])),
                          ]),
                        ).animate(
                            delay: Duration(milliseconds: e.key * 80))
                            .fadeIn()
                            .slideX(begin: 0.2),
                      );
                    }),
                  ])),
    );
  }
}