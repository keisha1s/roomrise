import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class LocalStreakService {
  // Prefix per user — diset saat login
  static String _userPrefix = '';

  static String get _key => '${_userPrefix}ai_scan_counts';
  static String get _coinKey => '${_userPrefix}total_coins';
  static String get _timestampKey => '${_userPrefix}ai_scan_timestamps';
  static String get _sessionsKey => '${_userPrefix}quest_sessions';
  static String get _frameKey => '${_userPrefix}companion_frame';
  static String get _logsKey => '${_userPrefix}companion_logs';
  static String get _xpKey => '${_userPrefix}companion_xp';
  static String get _vouchersKey => '${_userPrefix}claimed_vouchers';
  static String get _unlockedFramesKey => '${_userPrefix}unlocked_frames';

  /// Panggil setelah login berhasil
  static Future<void> setCurrentUser(String username) async {
    _userPrefix = '${username}_';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', username);
    print('=== setCurrentUser dipanggil: $username, prefix: $_userPrefix ===');
  }

  /// Panggil di main.dart saat app pertama buka
  static Future<void> initUser() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('current_user') ?? '';
    _userPrefix = user.isNotEmpty ? '${user}_' : '';
    print('=== initUser dipanggil: user=$user, prefix=$_userPrefix ===');
  }

  /// Panggil saat logout
  static Future<void> clearCurrentUser() async {
    print('=== clearCurrentUser dipanggil, prefix dikosongkan ===');
    _userPrefix = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
  }

  static String _fmt(DateTime d) =>
      "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  static Future<Map<String, int>> getAllCounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v as int));
    } catch (_) {
      return {};
    }
  }

  static Future<void> _saveAllCounts(Map<String, int> counts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(counts));
  }

  static Future<bool> isTodayAlreadyMarked() async {
    final counts = await getAllCounts();
    final today = _fmt(DateTime.now());
    return counts.containsKey(today);
  }

  static Future<void> markTodayDone() async {
    final counts = await getAllCounts();
    final today = _fmt(DateTime.now());
    counts[today] = (counts[today] ?? 0) + 1;
    await _saveAllCounts(counts);
    await recordUsageTimestamp();
  }

  static Future<void> recordUsageTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_timestampKey);
    Map<String, List<String>> data = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        data = decoded.map((k, v) => MapEntry(k, List<String>.from(v)));
      } catch (_) {}
    }
    final today = _fmt(DateTime.now());
    final nowTime = DateTime.now().toIso8601String();
    data[today] = (data[today] ?? [])..add(nowTime);
    await prefs.setString(_timestampKey, jsonEncode(data));
  }

  static Future<List<String>> getUsageTimesForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_timestampKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final dateKey = _fmt(date);
      if (!decoded.containsKey(dateKey)) return [];
      final timestamps = List<String>.from(decoded[dateKey]);
      return timestamps.map((t) {
        final dt = DateTime.parse(t);
        final hour = dt.hour.toString().padLeft(2, '0');
        final minute = dt.minute.toString().padLeft(2, '0');
        return "$hour:$minute";
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Set<String>> getAllDoneDates() async {
    final counts = await getAllCounts();
    return counts.keys.toSet();
  }

  static Future<int> getCountForDate(DateTime date) async {
    final counts = await getAllCounts();
    return counts[_fmt(date)] ?? 0;
  }

  static Future<bool> isDateDone(DateTime date) async {
    final count = await getCountForDate(date);
    return count > 0;
  }

  static Future<int> getCurrentStreak() async {
    final dates = await getAllDoneDates();
    if (dates.isEmpty) return 0;

    int streak = 0;
    DateTime cursor = DateTime.now();

    if (!dates.contains(_fmt(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!dates.contains(_fmt(cursor))) return 0;
    }

    while (dates.contains(_fmt(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static Future<int> getBestStreak() async {
    final dates = await getAllDoneDates();
    if (dates.isEmpty) return 0;

    final sorted = dates.map((s) => DateTime.parse(s)).toList()..sort();
    int best = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }

  static Future<int> getTotalDays() async {
    final dates = await getAllDoneDates();
    return dates.length;
  }

  static Future<int> getTotalUsageCount() async {
    final counts = await getAllCounts();
    int total = 0;
    for (final c in counts.values) {
      total += c;
    }
    return total;
  }

  static Future<double> getMonthlyActivePercent({DateTime? month}) async {
    final target = month ?? DateTime.now();
    final dates = await getAllDoneDates();
    final daysInMonth = DateTime(target.year, target.month + 1, 0).day;

    int activeCount = 0;
    for (final d in dates) {
      final parsed = DateTime.parse(d);
      if (parsed.year == target.year && parsed.month == target.month) {
        activeCount++;
      }
    }
    if (daysInMonth == 0) return 0;
    return (activeCount / daysInMonth).clamp(0, 1);
  }

  static Future<int> getActiveCountInMonth(DateTime month) async {
    final dates = await getAllDoneDates();
    int count = 0;
    for (final d in dates) {
      final parsed = DateTime.parse(d);
      if (parsed.year == month.year && parsed.month == month.month) {
        count++;
      }
    }
    return count;
  }

  static Future<Map<String, int>> getLast7DaysUsage() async {
    final counts = await getAllCounts();
    final result = <String, int>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _fmt(date);
      result[key] = counts[key] ?? 0;
    }
    return result;
  }

  static int calculateCoinReward(int improvementPercent) {
    if (improvementPercent >= 76) return 25;
    if (improvementPercent >= 51) return 15;
    if (improvementPercent >= 26) return 10;
    return 5;
  }

  static Future<int> addCoins(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_coinKey) ?? 0;
    final updated = current + amount;
    await prefs.setInt(_coinKey, updated);
    print('=== addCoins - prefix: $_userPrefix, key: $_coinKey, total: $updated ===');
    return updated;
  }

  static Future<int> getTotalCoins() async {
    print('=== getTotalCoins - prefix: $_userPrefix, key: $_coinKey ===');
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinKey) ?? 0;
  }

  static Future<int> processQuestReward(int improvementPercent) async {
    final coinFromImprovement = calculateCoinReward(improvementPercent);
    final streak = await getCurrentStreak();

    int bonus = 0;
    if ((streak + 1) % 7 == 0) {
      bonus = 5;
    }

    final totalEarned = coinFromImprovement + bonus;
    await addCoins(totalEarned);
    return totalEarned;
  }

  static Future<int> addCompanionXp(int improvementPercent, bool isNewStreakDay) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_xpKey) ?? 0;
    final earned = 10 + improvementPercent + (isNewStreakDay ? 5 : 0);
    final updated = current + earned;
    await prefs.setInt(_xpKey, updated);
    print('=== addCompanionXp - prefix: $_userPrefix, key: $_xpKey, total: $updated ===');
    return earned;
  }

  static Future<int> getCompanionXp() async {
    print('=== getCompanionXp - prefix: $_userPrefix, key: $_xpKey ===');
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_xpKey) ?? 0;
  }

  static Future<void> saveQuestSession({
    required File beforeImage,
    required File afterImage,
    required int beforeCount,
    required int afterCount,
    required int improvementPercent,
    required int coinsEarned,
    int? moodBefore,
    int? moodAfter,
  }) async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final sessionsDir = Directory('${docsDir.path}/quest_sessions');
      if (!await sessionsDir.exists()) {
        await sessionsDir.create(recursive: true);
      }

      final timestamp = DateTime.now();
      final sessionId = timestamp.millisecondsSinceEpoch.toString();

      final beforePath = '${sessionsDir.path}/before_$sessionId.jpg';
      final afterPath = '${sessionsDir.path}/after_$sessionId.jpg';

      await beforeImage.copy(beforePath);
      await afterImage.copy(afterPath);

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionsKey);
      List<Map<String, dynamic>> sessions = [];
      if (raw != null && raw.isNotEmpty) {
        try {
          sessions = (jsonDecode(raw) as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        } catch (_) {}
      }

      sessions.insert(0, {
        'id': sessionId,
        'beforePath': beforePath,
        'afterPath': afterPath,
        'beforeCount': beforeCount,
        'afterCount': afterCount,
        'improvement': improvementPercent,
        'coinsEarned': coinsEarned,
        'moodBefore': moodBefore,
        'moodAfter': moodAfter,
        'timestamp': timestamp.toIso8601String(),
      });

      await prefs.setString(_sessionsKey, jsonEncode(sessions));
      print('=== saveQuestSession - prefix: $_userPrefix, key: $_sessionsKey ===');
    } catch (e) {
      print('SAVE QUEST SESSION ERROR: $e');
    }
  }

  static Future<void> updateLastSessionMoodAfter(int moodAfter) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final sessions = (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (sessions.isNotEmpty) {
        sessions[0]['moodAfter'] = moodAfter;
        await prefs.setString(_sessionsKey, jsonEncode(sessions));
      }
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> getAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getSessionsForDate(DateTime date) async {
    final all = await getAllSessions();
    final dateKey = _fmt(date);
    return all.where((s) {
      final ts = DateTime.parse(s['timestamp'] as String);
      return _fmt(ts) == dateKey;
    }).toList();
  }

  static Future<void> deleteSession(String sessionId) async {
    final all = await getAllSessions();
    final target = all.firstWhere((s) => s['id'] == sessionId, orElse: () => {});
    if (target.isNotEmpty) {
      try {
        final beforeFile = File(target['beforePath'] as String);
        final afterFile = File(target['afterPath'] as String);
        if (await beforeFile.exists()) await beforeFile.delete();
        if (await afterFile.exists()) await afterFile.delete();
      } catch (_) {}
    }
    all.removeWhere((s) => s['id'] == sessionId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionsKey, jsonEncode(all));
  }

  static Future<void> setActiveFrame(String frameId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_frameKey, frameId);
  }

  static Future<String> getActiveFrame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_frameKey) ?? 'none';
  }

  static Future<Set<String>> getUnlockedFrames() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_unlockedFramesKey) ?? ['none'];
    return list.toSet();
  }

  static Future<void> unlockFrame(String frameId) async {
    final prefs = await SharedPreferences.getInstance();
    final unlocked = await getUnlockedFrames();
    unlocked.add(frameId);
    await prefs.setStringList(_unlockedFramesKey, unlocked.toList());
  }

  static Future<void> addCompanionLog(String message) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    List<Map<String, dynamic>> logs = [];
    if (raw != null && raw.isNotEmpty) {
      try {
        logs = (jsonDecode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (_) {}
    }
    logs.insert(0, {
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
    if (logs.length > 50) logs = logs.sublist(0, 50);
    await prefs.setString(_logsKey, jsonEncode(logs));
  }

  static Future<List<Map<String, dynamic>>> getCompanionLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _generateVoucherCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    String code = '';
    int seed = random;
    for (int i = 0; i < 6; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
      code += chars[seed % chars.length];
    }
    return 'RR-$code';
  }

  static Future<String> claimVoucher({
    required String rewardId,
    required String rewardName,
    required int cost,
  }) async {
    final code = _generateVoucherCode();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_vouchersKey);
    List<Map<String, dynamic>> vouchers = [];
    if (raw != null && raw.isNotEmpty) {
      try {
        vouchers = (jsonDecode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (_) {}
    }
    vouchers.insert(0, {
      'code': code,
      'rewardId': rewardId,
      'rewardName': rewardName,
      'cost': cost,
      'claimedAt': DateTime.now().toIso8601String(),
      'used': false,
      'usedAt': null,
    });
    await prefs.setString(_vouchersKey, jsonEncode(vouchers));
    return code;
  }

  static Future<List<Map<String, dynamic>>> getAllVouchers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_vouchersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> markVoucherUsed(String code) async {
    final vouchers = await getAllVouchers();
    final idx = vouchers.indexWhere((v) => v['code'] == code);
    if (idx != -1) {
      vouchers[idx]['used'] = true;
      vouchers[idx]['usedAt'] = DateTime.now().toIso8601String();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_vouchersKey, jsonEncode(vouchers));
    }
  }

  static Future<bool> hasUnusedVoucherForReward(String rewardId) async {
    final vouchers = await getAllVouchers();
    return vouchers.any((v) => v['rewardId'] == rewardId && v['used'] == false);
  }
}