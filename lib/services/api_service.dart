import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_strings.dart';

class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _base = AppStrings.baseUrl;

  static Future<String?> getToken() async =>
      await _storage.read(key: "auth_token");
  static Future<void> saveToken(String t) async =>
      await _storage.write(key: "auth_token", value: t);
  static Future<void> clearToken() async =>
      await _storage.delete(key: "auth_token");

  static Future<Map<String, String>> _authHeader() async {
    final t = await getToken();
    return {
      "Content-Type": "application/json",
      if (t != null) "Authorization": "Bearer $t"
    };
  }

  static Future<Map<String, String>> _authHeaderMultipart() async {
    final t = await getToken();
    return {if (t != null) "Authorization": "Bearer $t"};
  }

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? confirmPassword,
    String? captchaToken,
  }) async {
    final body = {
      "username": username,
      "email": email,
      "password": password,
      "confirm_password": confirmPassword ?? password,
      if (captchaToken != null) "captcha_token": captchaToken,
    };
    final res = await http.post(Uri.parse("$_base/register"),
        headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> login(
      {required String username, required String password}) async {
    final res = await http.post(Uri.parse("$_base/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> loginGoogle(String idToken) async {
    final res = await http.post(Uri.parse("$_base/auth/google"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id_token": idToken}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final res = await http.post(Uri.parse("$_base/forgot-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final res =
        await http.get(Uri.parse("$_base/me"), headers: await _authHeader());
    return jsonDecode(res.body);
  }

  static Future<void> updateUsername(String username) async {
    await http.patch(Uri.parse("$_base/profile/username"),
        headers: await _authHeader(), body: jsonEncode({"username": username}));
  }

  static Future<Map<String, dynamic>> getDashboard() async {
    final res = await http.get(Uri.parse("$_base/dashboard"),
        headers: await _authHeader());
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> getLeaderboard() async {
    final res = await http.get(Uri.parse("$_base/leaderboard"),
        headers: await _authHeader());
    final data = jsonDecode(res.body);
    return data is List ? data : (data["leaderboard"] ?? data["data"] ?? []);
  }

  static Future<Map<String, dynamic>> getStreak() async {
    final res = await http.get(Uri.parse("$_base/streak"),
        headers: await _authHeader());
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> startQuest({int mood = 3}) async {
    final res = await http.post(
      Uri.parse("$_base/quest/start"),
      headers: await _authHeader(),
      body: jsonEncode({"mood": mood}),
    );
    return jsonDecode(res.body);
  }

  // Upload foto BEFORE — backend AI analisis jumlah barang
  static Future<Map<String, dynamic>> uploadBeforeImage(
      int sessionId, File imageFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$_base/quest/$sessionId/before-image"),
    );
    request.headers.addAll(await _authHeaderMultipart());
    request.files
        .add(await http.MultipartFile.fromPath('file', imageFile.path));
    final response = await request.send();
    final body = await response.stream.bytesToString();
    return jsonDecode(body);
  }

  // Upload foto AFTER — backend AI analisis improvement
  static Future<Map<String, dynamic>> uploadAfterImage(
      int sessionId, File imageFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$_base/quest/$sessionId/after-image"),
    );
    request.headers.addAll(await _authHeaderMultipart());
    request.files
        .add(await http.MultipartFile.fromPath('file', imageFile.path));
    final response = await request.send();
    final body = await response.stream.bytesToString();
    return jsonDecode(body);
  }

  static Future<List<dynamic>> getQuestSteps(String sessionId) async {
    final res = await http.get(Uri.parse("$_base/quest/$sessionId/steps"),
        headers: await _authHeader());
    final data = jsonDecode(res.body);
    return data is List ? data : (data["steps"] ?? []);
  }

  static Future<Map<String, dynamic>> completeStep(
      String sessionId, String stepId) async {
    final res = await http.patch(
        Uri.parse("$_base/quest/$sessionId/steps/$stepId/done"),
        headers: await _authHeader());
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> completeQuest(int sessionId,
      {int moodAfter = 3}) async {
    final res = await http.post(
      Uri.parse("$_base/quest/$sessionId/complete"),
      headers: await _authHeader(),
      body: jsonEncode({"mood_after": moodAfter}),
    );
    return jsonDecode(res.body);
  }

  static Future<List<dynamic>> getRewards() async {
    final res = await http.get(Uri.parse("$_base/rewards"),
        headers: await _authHeader());
    final data = jsonDecode(res.body);
    return data is List ? data : (data["rewards"] ?? []);
  }

  static Future<List<dynamic>> getBadges() async {
    final res = await http.get(Uri.parse("$_base/badges"),
        headers: await _authHeader());
    final data = jsonDecode(res.body);
    return data is List ? data : (data["badges"] ?? []);
  }

  static Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final res = await http.post(
      Uri.parse("$_base/reset-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "otp": otp,
        "new_password": newPassword,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['detail'] ?? 'Gagal reset password');
    }
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse("$_base/logout"), headers: await _authHeader());
    } catch (_) {}
    await clearToken();
  }

  static Future<void> sendDeviceToken(String fcmToken) async {
    try {
      await http.post(Uri.parse("$_base/device-token"),
          headers: await _authHeader(), body: jsonEncode({"token": fcmToken}));
    } catch (_) {}
  }
}
