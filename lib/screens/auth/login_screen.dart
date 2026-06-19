import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/local_streak_service.dart';
import '../../widgets/house_mascot.dart';
import '../dashboard/main_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (_usernameCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = "Username dan kata sandi wajib diisi");
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.login(
        username: _usernameCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (res["access_token"] != null) {
        await ApiService.saveToken(res["access_token"]);
        await LocalStreakService.setCurrentUser(_usernameCtrl.text.trim());
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (_) => false,
        );
      } else {
        setState(() => _error = res["detail"]?.toString() ?? "Username atau kata sandi salah");
      }
    } catch (_) {
      setState(() => _error = "Terjadi kesalahan. Coba lagi.");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _loading = true);
    try {
      final res = await AuthService.signInWithGoogle();
      if (!mounted) return;
      if (res != null && res["access_token"] != null) {
        // Ambil username dari profile setelah Google login
        final profile = await ApiService.getProfile();
        final username = profile["username"] ?? profile["email"] ?? "user";
        await LocalStreakService.setCurrentUser(username);
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (_) => false,
        );
      } else {
        setState(() { _error = "Google Sign-In gagal"; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = "Terjadi kesalahan. Coba lagi."; _loading = false; });
    }
  }

  @override
  void dispose() { _usernameCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFFE8F5E9), Color(0xFF81C784), Color(0xFF2E7D32)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0.0, 0.4, 1.0])),
      child: SafeArea(child: SingleChildScrollView(child: Column(children: [
        const SizedBox(height: 16),
        const Align(alignment: Alignment.topLeft,
            child: Padding(padding: EdgeInsets.only(left: 24),
                child: Text("Login", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.black54)))),
        const SizedBox(height: 8),
        const HouseMascot(size: 80).animate().scale(duration: 500.ms),
        const SizedBox(height: 8),
        const Text("Ayo Masuk!",
            style: TextStyle(fontFamily: "Poppins", fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1F))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text("Belum menjadi RoomRise? ", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.black54)),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: const Text("daftar di sini", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Color(0xFF2E7D32),
                decoration: TextDecoration.underline, decorationColor: Color(0xFF2E7D32)))),
        ]),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4))),
                child: Column(children: [
                  if (_error != null) Container(
                    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: const TextStyle(fontFamily: "Poppins", fontSize: 12, color: AppColors.error))),
                    ])),
                  _DarkTextField(hint: "Nama Pengguna", icon: Icons.person_outline, ctrl: _usernameCtrl),
                  const SizedBox(height: 12),
                  _DarkTextField(hint: "Kata Sandi", icon: Icons.lock_outline, ctrl: _passCtrl, isPassword: true),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                      child: const Text("Lupa kata sandi?",
                          style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.white70)))),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _login,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B3A1F),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text("Masuk", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                              SizedBox(width: 8), Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                            ]),
                    )),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.5))),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("atau", style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.white70))),
                    Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.5))),
                  ]),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _SocialBtn(child: const Icon(Icons.sports_esports, color: Color(0xFF4285F4), size: 22), onTap: () {}),
                    const SizedBox(width: 12),
                    _SocialBtn(child: const Icon(Icons.apple, color: Colors.black, size: 24), onTap: () {}),
                    const SizedBox(width: 12),
                    _SocialBtn(child: const Text("G", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFEA4335), fontFamily: "Poppins")), onTap: _googleSignIn),
                    const SizedBox(width: 12),
                    _SocialBtn(child: const Text("f", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1877F2), fontFamily: "Poppins")), onTap: () {}),
                  ]),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text("RoomRise ada untuk Tumbuh Bersama",
            style: TextStyle(fontFamily: "Poppins", fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 24),
      ]))),
    ),
  );
}

class _DarkTextField extends StatefulWidget {
  final String hint; final IconData icon; final TextEditingController ctrl;
  final bool isPassword;
  const _DarkTextField({required this.hint, required this.icon, required this.ctrl, this.isPassword = false});
  @override State<_DarkTextField> createState() => _DarkTextFieldState();
}
class _DarkTextFieldState extends State<_DarkTextField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.ctrl, obscureText: widget.isPassword && _obscure,
    style: const TextStyle(fontFamily: "Poppins", fontSize: 14, color: Colors.white),
    decoration: InputDecoration(
      hintText: widget.hint,
      hintStyle: TextStyle(fontFamily: "Poppins", color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
      prefixIcon: Icon(widget.icon, color: Colors.white70, size: 20),
      suffixIcon: widget.isPassword ? IconButton(
        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white70, size: 20),
        onPressed: () => setState(() => _obscure = !_obscure)) : null,
      filled: true, fillColor: Colors.white.withValues(alpha: 0.15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white54)),
    ),
  );
}

class _SocialBtn extends StatelessWidget {
  final Widget child; final VoidCallback onTap;
  const _SocialBtn({required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 52, height: 52,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)]),
      child: Center(child: child)),
  );
}