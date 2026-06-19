import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../services/local_streak_service.dart';
import '../../widgets/companion_widget.dart';

class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});
  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  bool _loading = true;
  int _streak = 0;
  int _bestStreak = 0;
  int _totalUsage = 0;
  int _totalCoinsEarnedEver = 0;
  int _myCoins = 0;
  int _xp = 0;
  String _activeFrame = 'none';
  Set<String> _unlockedFrames = {'none'};
  List<Map<String, dynamic>> _logs = [];
  String _achievementCategory = "usage";
  int? _lastMoodAfter;
  int? _lastMoodBefore;

  final List<Map<String, dynamic>> _stages = const [
    {"key": "seed", "label": "Pemula", "icon": Icons.inbox_rounded, "xp": 0, "desc": "Baru mulai beres-beres"},
    {"key": "sprout", "label": "Perapih Aktif", "icon": Icons.cleaning_services_rounded, "xp": 100, "desc": "Rutin decluttering"},
    {"key": "small_plant", "label": "Organizer Handal", "icon": Icons.inventory_2_rounded, "xp": 300, "desc": "Barang tertata rapi"},
    {"key": "blooming", "label": "Minimalis Pro", "icon": Icons.auto_awesome_rounded, "xp": 600, "desc": "Ruangan bersih dan nyaman"},
    {"key": "giant_tree", "label": "Master Declutterer", "icon": Icons.workspace_premium_rounded, "xp": 1000, "desc": "Sang ahli ruang hidup"},
  ];

  final List<Map<String, dynamic>> _frames = const [
    {"id": "none", "name": "Tanpa Frame", "cost": 0, "icon": Icons.circle_outlined},
    {"id": "stars", "name": "Bintang Berkilau", "cost": 30, "icon": Icons.auto_awesome_rounded},
    {"id": "ring", "name": "Cincin Cahaya", "cost": 50, "icon": Icons.blur_circular_rounded},
    {"id": "crown", "name": "Mahkota Juara", "cost": 80, "icon": Icons.workspace_premium_rounded},
    {"id": "sparkle", "name": "Kilau Berlian", "cost": 60, "icon": Icons.diamond_rounded},
    {"id": "halo", "name": "Lingkaran Suci", "cost": 70, "icon": Icons.brightness_7_rounded},
    {"id": "fire", "name": "Aura Api Semangat", "cost": 90, "icon": Icons.local_fire_department_rounded},
    {"id": "rainbow", "name": "Pelangi Ceria", "cost": 100, "icon": Icons.gradient_rounded},
    {"id": "leaf", "name": "Daun Segar", "cost": 40, "icon": Icons.eco_rounded},
    {"id": "trophy", "name": "Trofi Emas", "cost": 120, "icon": Icons.emoji_events_rounded},
  ];

  final List<Map<String, dynamic>> _usageAchievements = const [
    {"threshold": 5, "title": "Langkah Awal", "icon": Icons.flag_rounded},
    {"threshold": 10, "title": "Mulai Konsisten", "icon": Icons.trending_up_rounded},
    {"threshold": 25, "title": "Rajin Beres-beres", "icon": Icons.star_rounded},
    {"threshold": 50, "title": "Master Declutter", "icon": Icons.workspace_premium_rounded},
    {"threshold": 100, "title": "Legenda Kamar Rapi", "icon": Icons.emoji_events_rounded},
  ];

  final List<Map<String, dynamic>> _streakAchievements = const [
    {"threshold": 3, "title": "Mulai Membiasakan", "icon": Icons.local_fire_department_rounded},
    {"threshold": 7, "title": "Seminggu Penuh", "icon": Icons.calendar_view_week_rounded},
    {"threshold": 14, "title": "Dua Minggu Beruntun", "icon": Icons.date_range_rounded},
    {"threshold": 30, "title": "Sebulan Konsisten", "icon": Icons.calendar_month_rounded},
    {"threshold": 60, "title": "Dua Bulan Tak Terkalahkan", "icon": Icons.military_tech_rounded},
  ];

  final List<Map<String, dynamic>> _coinAchievements = const [
    {"threshold": 50, "title": "Pengumpul Pemula", "icon": Icons.savings_rounded},
    {"threshold": 100, "title": "Kolektor Koin", "icon": Icons.account_balance_wallet_rounded},
    {"threshold": 250, "title": "Investor Kecil", "icon": Icons.trending_up_rounded},
    {"threshold": 500, "title": "Sultan Decluttering", "icon": Icons.diamond_rounded},
    {"threshold": 1000, "title": "Crazy Rich Roomie", "icon": Icons.workspace_premium_rounded},
  ];

  final List<String> _dailyMessages = const [
    "Setiap barang yang kamu rapikan adalah langkah kecil menuju ruang yang lebih nyaman. Terus semangat!",
    "Kamar rapi, pikiran jadi lebih jernih. Yuk lanjutkan progresmu hari ini!",
    "Konsistensi kecil setiap hari akan membawa perubahan besar. Aku bangga sama kamu!",
    "Ruang yang bersih adalah cermin dari pikiran yang tenang. Kamu sudah di jalan yang benar!",
    "Jangan menyerah, satu barang pun yang dirapikan tetap progress. Aku selalu di sini!",
    "Hari ini adalah kesempatan baru untuk bikin kamarmu lebih nyaman. Ayo mulai!",
    "Aku senang lihat kamu terus berusaha. Semangat terus ya!",
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final streak = await LocalStreakService.getCurrentStreak();
    final bestStreak = await LocalStreakService.getBestStreak();
    final usage = await LocalStreakService.getTotalUsageCount();
    final coins = await LocalStreakService.getTotalCoins();
    final xp = await LocalStreakService.getCompanionXp();
    final frame = await LocalStreakService.getActiveFrame();
    final unlocked = await LocalStreakService.getUnlockedFrames();
    final logs = await LocalStreakService.getCompanionLogs();

    final sessions = await LocalStreakService.getAllSessions();
    int totalEverEarned = 0;
    for (final s in sessions) {
      totalEverEarned += (s['coinsEarned'] as int? ?? 0);
    }

    int? lastMoodAfter;
    int? lastMoodBefore;
    if (sessions.isNotEmpty) {
      lastMoodAfter = sessions[0]['moodAfter'] as int?;
      lastMoodBefore = sessions[0]['moodBefore'] as int?;
    }

    print('DEBUG MOOD - lastMoodAfter: $lastMoodAfter, lastMoodBefore: $lastMoodBefore, streak: $streak, sessionsCount: ${sessions.length}');

    setState(() {
      _streak = streak;
      _bestStreak = bestStreak;
      _totalUsage = usage;
      _myCoins = coins;
      _xp = xp;
      _totalCoinsEarnedEver = totalEverEarned;
      _activeFrame = frame;
      _unlockedFrames = unlocked;
      _logs = logs;
      _lastMoodAfter = lastMoodAfter;
      _lastMoodBefore = lastMoodBefore;
      _loading = false;
    });
  }

  String get _currentStageKey {
    String key = "seed";
    for (final s in _stages) {
      if (_xp >= (s["xp"] as int)) key = s["key"] as String;
    }
    return key;
  }

  String get _currentStageLabel {
    final stage = _stages.firstWhere((s) => s["key"] == _currentStageKey,
        orElse: () => _stages.first);
    return stage["label"] as String;
  }

  String get _todayMessage {
    final dayIndex = DateTime.now().day % _dailyMessages.length;
    return _dailyMessages[dayIndex];
  }

  String get _moodLabel {
    if (_streak == 0) return "Sedih";
    if (_streak < 4) return "Netral";
    return "Senang";
  }

  String get _moodMessage {
    if (_lastMoodAfter != null) {
      if (_lastMoodAfter! <= 2) {
        return "Aku lihat perasaanmu kurang baik setelah quest terakhir. Tidak apa-apa, istirahat dulu juga oke!";
      } else if (_lastMoodAfter == 3) {
        return "Quest terakhirmu lumayan netral ya. Semoga makin baik lagi besok!";
      } else {
        if (_streak == 0) {
          return "Mood terakhirmu bagus, tapi streak putus. Yuk mulai lagi biar makin semangat!";
        }
        return "Mood terakhirmu bagus dan streak kamu jalan terus! Aku senang banget!";
      }
    }
    if (_streak == 0) return "Aku jadi sedih kalau streak putus... yuk mulai lagi hari ini!";
    if (_streak < 4) return "Aku lihat kamu sudah mulai, ayo terus lanjutkan!";
    return "Wah, streak kamu makin panjang! Aku jadi semangat juga nih!";
  }

  IconData get _moodIcon {
    if (_lastMoodAfter != null) {
      if (_lastMoodAfter! <= 2) return Icons.sentiment_dissatisfied_rounded;
      if (_lastMoodAfter == 3) return Icons.sentiment_neutral_rounded;
      return Icons.sentiment_very_satisfied_rounded;
    }
    if (_streak == 0) return Icons.sentiment_dissatisfied_rounded;
    if (_streak < 4) return Icons.sentiment_neutral_rounded;
    return Icons.sentiment_very_satisfied_rounded;
  }

  Color get _moodColor {
    if (_lastMoodAfter != null) {
      if (_lastMoodAfter! <= 2) return AppColors.error;
      if (_lastMoodAfter == 3) return AppColors.warning;
      return AppColors.success;
    }
    if (_streak == 0) return AppColors.error;
    if (_streak < 4) return AppColors.warning;
    return AppColors.success;
  }

  String get _moodLabelDisplay {
    // Label "Senang/Netral/Sedih" yang ditampilkan, kini ikut mood after kalau ada
    if (_lastMoodAfter != null) {
      if (_lastMoodAfter! <= 2) return "Sedih";
      if (_lastMoodAfter == 3) return "Netral";
      return "Senang";
    }
    return _moodLabel;
  }

  String? get _moodChangeText {
    if (_lastMoodBefore == null || _lastMoodAfter == null) return null;
    final diff = _lastMoodAfter! - _lastMoodBefore!;
    if (diff > 0) return "Mood kamu naik setelah beres-beres terakhir!";
    if (diff < 0) return "Mood kamu turun setelah beres-beres terakhir.";
    return "Mood kamu tetap sama setelah beres-beres terakhir.";
  }

  List<Map<String, dynamic>> get _activeAchievements {
    switch (_achievementCategory) {
      case "streak": return _streakAchievements;
      case "coin": return _coinAchievements;
      default: return _usageAchievements;
    }
  }

  int get _activeAchievementValue {
    switch (_achievementCategory) {
      case "streak": return _bestStreak;
      case "coin": return _totalCoinsEarnedEver;
      default: return _totalUsage;
    }
  }

  String get _activeAchievementUnit {
    switch (_achievementCategory) {
      case "streak": return "hari streak terbaik";
      case "coin": return "koin terkumpul";
      default: return "kali pakai AI scan";
    }
  }

  Future<void> _selectFrame(String frameId, int cost) async {
    final unlocked = _unlockedFrames.contains(frameId);
    if (!unlocked) {
      if (_myCoins < cost) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Koin kamu belum cukup! Butuh $cost koin"),
            backgroundColor: AppColors.error));
        return;
      }
      await LocalStreakService.addCoins(-cost);
      await LocalStreakService.unlockFrame(frameId);
    }
    await LocalStreakService.setActiveFrame(frameId);
    _load();
  }

  Widget _buildFrameDecoration() {
    switch (_activeFrame) {
      case 'stars':
        return Stack(children: List.generate(6, (i) => Positioned(
          left: 75 + 65 * (i % 3 == 0 ? -1 : 1) * (0.4 + i * 0.15),
          top: 20.0 + (i * 18 % 100),
          child: Icon(Icons.star_rounded,
              color: Colors.white.withValues(alpha: 0.7), size: 14 + (i % 3) * 4)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(duration: (600 + i * 100).ms),
        )));
      case 'ring':
        return Container(width: 140, height: 140,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 3)))
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 4000.ms);
      case 'crown':
        return const Positioned(top: 0,
            child: Icon(Icons.workspace_premium_rounded,
                color: Color(0xFFFFD700), size: 32));
      case 'sparkle':
        return Container(width: 130, height: 130,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  Colors.white.withValues(alpha: 0.3), Colors.transparent])))
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 1000.ms);
      case 'halo':
        return Positioned(top: 5,
            child: Container(width: 60, height: 16,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFFD700), width: 3))));
      case 'fire':
        return Stack(children: List.generate(4, (i) => Positioned(
          bottom: 10.0 + i * 5,
          left: 60 + (i % 2 == 0 ? -1 : 1) * 30.0,
          child: Icon(Icons.local_fire_department_rounded,
              color: const Color(0xFFFF8C42).withValues(alpha: 0.6), size: 18)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -8, duration: (700 + i * 100).ms),
        )));
      case 'rainbow':
        return Container(width: 140, height: 140,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(colors: [
                  Colors.red, Colors.orange, Colors.yellow, Colors.green,
                  Colors.blue, Colors.purple, Colors.red,
                ], transform: GradientRotation(0))))
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 3000.ms);
      case 'leaf':
        return Stack(children: List.generate(4, (i) => Positioned(
          top: 10.0 + i * 25,
          left: i % 2 == 0 ? 10.0 : 110.0,
          child: Icon(Icons.eco_rounded,
              color: Colors.white.withValues(alpha: 0.6), size: 16),
        )));
      case 'trophy':
        return const Positioned(top: -5,
            child: Icon(Icons.emoji_events_rounded,
                color: Color(0xFFFFD700), size: 36));
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeAchievements = _activeAchievements;
    final activeValue = _activeAchievementValue;
    final unit = _activeAchievementUnit;
    final allUnlocked = activeAchievements.every((a) => activeValue >= (a["threshold"] as int));
    final level = (_xp ~/ 100) + 1;
    final xpInLevel = _xp % 100;
    final moodChangeText = _moodChangeText;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Companion"), backgroundColor: Colors.white, elevation: 0,
          bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primary,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF6FCF97), AppColors.primary]),
                      borderRadius: BorderRadius.circular(24)),
                    child: Column(children: [
                      SizedBox(
                        height: 150,
                        child: Stack(alignment: Alignment.center, children: [
                          _buildFrameDecoration(),
                          CompanionWidget(stage: _currentStageKey, size: 120)
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveY(begin: 0, end: _streak > 0 ? -14 : -4,
                                  duration: _streak > 0 ? 1200.ms : 2000.ms),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      const Text("Ruanganmu makin tertata!", style: TextStyle(fontFamily: "Poppins", fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text("Level $level: $_currentStageLabel • $_xp XP",
                          style: const TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.white70)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 200,
                          child: LinearProgressIndicator(
                            value: xpInLevel / 100,
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation(Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text("$xpInLevel/100 XP ke level berikutnya",
                          style: const TextStyle(fontFamily: "Poppins", fontSize: 10, color: Colors.white60)),
                    ]),
                  ).animate().fadeIn(),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: _moodColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _moodColor.withValues(alpha: 0.3))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(_moodIcon, color: _moodColor, size: 32),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Mood: $_moodLabelDisplay", style: TextStyle(fontFamily: "Poppins",
                              fontSize: 13, fontWeight: FontWeight.w700, color: _moodColor)),
                          const SizedBox(height: 2),
                          Text(_moodMessage, style: const TextStyle(fontFamily: "Poppins",
                              fontSize: 12, color: AppColors.textSecondary)),
                        ])),
                      ]),
                      if (moodChangeText != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8)),
                          child: Row(children: [
                            Icon(
                                (_lastMoodAfter ?? 3) > (_lastMoodBefore ?? 3)
                                    ? Icons.trending_up_rounded
                                    : (_lastMoodAfter ?? 3) < (_lastMoodBefore ?? 3)
                                        ? Icons.trending_down_rounded
                                        : Icons.trending_flat_rounded,
                                size: 14, color: _moodColor),
                            const SizedBox(width: 6),
                            Expanded(child: Text(moodChangeText,
                                style: TextStyle(fontFamily: "Poppins", fontSize: 11,
                                    color: _moodColor, fontWeight: FontWeight.w600))),
                          ]),
                        ),
                      ],
                    ]),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Row(children: [
                        Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text("Pesan dari Pendampingmu:", style: TextStyle(fontFamily: "Poppins", fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ]),
                      const SizedBox(height: 8),
                      Text('"$_todayMessage"',
                          style: const TextStyle(fontFamily: "Poppins", fontSize: 13, color: AppColors.textPrimary, height: 1.6)),
                    ]),
                  ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 24),

                  Align(alignment: Alignment.centerLeft,
                      child: Text("Hiasi Companionmu ($_myCoins Koin)",
                          style: const TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10,
                      childAspectRatio: 0.9),
                    itemCount: _frames.length,
                    itemBuilder: (ctx, i) {
                      final f = _frames[i];
                      final id = f["id"] as String;
                      final cost = f["cost"] as int;
                      final isActive = _activeFrame == id;
                      final isUnlocked = _unlockedFrames.contains(id);
                      return GestureDetector(
                        onTap: () => _selectFrame(id, cost),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: isActive ? AppColors.primary : AppColors.lightGray,
                                width: isActive ? 2 : 1)),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(f["icon"] as IconData,
                                color: isActive ? AppColors.primary : AppColors.textSecondary, size: 22),
                            const SizedBox(height: 4),
                            Text(f["name"] as String, textAlign: TextAlign.center, maxLines: 2,
                                style: TextStyle(fontFamily: "Poppins", fontSize: 9,
                                    color: isActive ? AppColors.primary : AppColors.textSecondary,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(isUnlocked ? (isActive ? "Aktif" : "Pakai") : "$cost Koin",
                                style: TextStyle(fontFamily: "Poppins", fontSize: 9,
                                    color: isUnlocked ? AppColors.success : AppColors.accent,
                                    fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      );
                    },
                  ).animate(delay: 200.ms).fadeIn(),
                  const SizedBox(height: 24),

                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Achievement", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600)),
                    if (allUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Text("Kategori Selesai!",
                            style: TextStyle(fontFamily: "Poppins", fontSize: 10,
                                color: AppColors.success, fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    _CategoryTab(label: "Pemakaian", icon: Icons.touch_app_rounded,
                        active: _achievementCategory == "usage",
                        onTap: () => setState(() => _achievementCategory = "usage")),
                    const SizedBox(width: 8),
                    _CategoryTab(label: "Streak", icon: Icons.local_fire_department_rounded,
                        active: _achievementCategory == "streak",
                        onTap: () => setState(() => _achievementCategory = "streak")),
                    const SizedBox(width: 8),
                    _CategoryTab(label: "Koin", icon: Icons.monetization_on_rounded,
                        active: _achievementCategory == "coin",
                        onTap: () => setState(() => _achievementCategory = "coin")),
                  ]),
                  const SizedBox(height: 12),
                  ...activeAchievements.asMap().entries.map((e) {
                    final a = e.value;
                    final threshold = a["threshold"] as int;
                    final unlocked = activeValue >= threshold;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: unlocked ? AppColors.accent.withValues(alpha: 0.08) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: unlocked ? AppColors.accent : AppColors.lightGray)),
                      child: Row(children: [
                        Container(width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: unlocked ? AppColors.accent.withValues(alpha: 0.15) : AppColors.secondary,
                            borderRadius: BorderRadius.circular(12)),
                          child: Icon(a["icon"] as IconData, size: 24,
                              color: unlocked ? AppColors.accent : AppColors.textSecondary)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(a["title"] as String, style: TextStyle(fontFamily: "Poppins", fontSize: 14, fontWeight: FontWeight.w600,
                              color: unlocked ? AppColors.accent : AppColors.textPrimary)),
                          Text("$threshold $unit ($activeValue/$threshold)",
                              style: const TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.textSecondary)),
                        ])),
                        Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                            color: unlocked ? AppColors.success : AppColors.lightGray),
                      ]),
                    ).animate(delay: Duration(milliseconds: 250 + e.key * 60)).fadeIn().slideX(begin: 0.2);
                  }),
                  const SizedBox(height: 24),

                  const Align(alignment: Alignment.centerLeft,
                      child: Text("Tahapan Perkembanganmu", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 12),
                  ..._stages.asMap().entries.map((e) {
                    final s = e.value;
                    final isCurrent = s["key"] == _currentStageKey;
                    final isDone = _xp >= (s["xp"] as int);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isCurrent ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isCurrent ? AppColors.primary : AppColors.lightGray)),
                      child: Row(children: [
                        Container(width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: isCurrent ? AppColors.primary.withValues(alpha: 0.15) : AppColors.secondary,
                            borderRadius: BorderRadius.circular(12)),
                          child: Icon(s["icon"] as IconData, size: 24,
                              color: isCurrent ? AppColors.primary : AppColors.textSecondary)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s["label"] as String, style: TextStyle(fontFamily: "Poppins", fontSize: 14, fontWeight: FontWeight.w600,
                              color: isCurrent ? AppColors.primary : AppColors.textPrimary)),
                          Text("${s["xp"]} XP • ${s["desc"]}", style: const TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.textSecondary)),
                        ])),
                        if (isCurrent)
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                              child: const Text("Saat ini", style: TextStyle(fontFamily: "Poppins", fontSize: 11, color: Colors.white)))
                        else if (isDone)
                          const Icon(Icons.check_circle_rounded, color: AppColors.success)
                        else
                          const Icon(Icons.lock_outline_rounded, color: AppColors.lightGray),
                      ]),
                    ).animate(delay: Duration(milliseconds: 300 + e.key * 60)).fadeIn().slideX(begin: 0.2);
                  }),
                  const SizedBox(height: 24),

                  if (_logs.isNotEmpty) ...[
                    const Align(alignment: Alignment.centerLeft,
                        child: Text("Riwayat Obrolan", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600))),
                    const SizedBox(height: 12),
                    ..._logs.take(10).map((log) {
                      final ts = DateTime.parse(log['timestamp'] as String);
                      final dateStr = DateFormat('d MMM, HH:mm').format(ts);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.lightGray)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.smart_toy_rounded, color: AppColors.primary, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(log['message'] as String,
                                style: const TextStyle(fontFamily: "Poppins", fontSize: 12, color: AppColors.textPrimary)),
                            const SizedBox(height: 4),
                            Text(dateStr, style: const TextStyle(fontFamily: "Poppins", fontSize: 10, color: AppColors.textSecondary)),
                          ])),
                        ]),
                      );
                    }),
                  ],
                ]),
              ),
            ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final String label; final IconData icon; final bool active; final VoidCallback onTap;
  const _CategoryTab({required this.label, required this.icon, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.primary : AppColors.lightGray),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: active ? Colors.white : AppColors.textSecondary),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontFamily: "Poppins", fontSize: 11, fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textSecondary)),
        ]),
      ),
    ),
  );
}