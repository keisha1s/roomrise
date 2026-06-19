import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/house_mascot.dart';
import '../dashboard/main_screen.dart';
import 'login_screen.dart';
import 'register_success_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.register(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        confirmPassword: _confirmPassCtrl.text,
      );
      if (res["id"] != null || res["access_token"] != null) {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => RegisterSuccessScreen(username: _usernameCtrl.text.trim())),
            (_) => false);
      } else {
        final detail = res["detail"];
        String msg = "Pendaftaran gagal";
        if (detail is List) {
          msg = detail.map((e) => e["msg"]?.toString() ?? "").where((s) => s.isNotEmpty).join("\n");
        } else if (detail is String) {
          msg = detail;
        }
        setState(() => _error = msg);
      }
    } catch (e) {
      setState(() => _error = "Terjadi kesalahan: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _loading = true);
    final res = await AuthService.signInWithGoogle();
    if (!mounted) return;
    if (res != null && res["access_token"] != null) {
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const MainScreen()), (_) => false);
    } else {
      setState(() { _error = "Google Sign-In gagal"; _loading = false; });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose(); _usernameCtrl.dispose();
    _passCtrl.dispose(); _confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity, height: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFFE8F5E9), Color(0xFF81C784), Color(0xFF2E7D32)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        stops: [0.0, 0.4, 1.0])),
      child: SafeArea(child: SingleChildScrollView(child: Column(children: [
        const SizedBox(height: 16),
        const Align(alignment: Alignment.topLeft,
            child: Padding(padding: EdgeInsets.only(left: 24),
                child: Text("Sign Up", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.black54)))),
        const SizedBox(height: 8),
        const HouseMascot(size: 80).animate().scale(duration: 500.ms),
        const SizedBox(height: 8),
        const Text("Daftarkan Diri Anda!",
            style: TextStyle(fontFamily: "Poppins", fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF1B3A1F))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text("Sudah menjadi RoomRise? ", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.black54)),
          GestureDetector(
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: const Text("Masuk di sini", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Color(0xFF2E7D32),
                decoration: TextDecoration.underline, decorationColor: Color(0xFF2E7D32)))),
        ]),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4))),
                child: Form(key: _formKey, child: Column(children: [
                  if (_error != null) Container(
                    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: const TextStyle(fontFamily: "Poppins", fontSize: 12, color: AppColors.error))),
                    ])),
                  _Field(hint: "Email", icon: Icons.email_outlined, ctrl: _emailCtrl,
                      keyboard: TextInputType.emailAddress,
                      validator: (v) => v!.contains("@") ? null : "Email tidak valid"),
                  const SizedBox(height: 10),
                  _Field(hint: "Nama Pengguna", icon: Icons.person_outline, ctrl: _usernameCtrl,
                      validator: (v) => v!.length >= 3 ? null : "Minimal 3 karakter"),
                  const SizedBox(height: 10),
                  _Field(hint: "Kata Sandi", icon: Icons.lock_outline, ctrl: _passCtrl, isPassword: true,
                      validator: (v) => v!.length >= 8 ? null : "Minimal 8 karakter"),
                  const SizedBox(height: 10),
                  _Field(hint: "Konfirmasi Kata Sandi", icon: Icons.lock_outline, ctrl: _confirmPassCtrl, isPassword: true,
                      validator: (v) => v == _passCtrl.text ? null : "Kata sandi tidak cocok"),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B3A1F),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text("Daftar", style: TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, color: Colors.white, size: 18),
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
                ])),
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

class _Field extends StatefulWidget {
  final String hint; final IconData icon; final TextEditingController ctrl;
  final bool isPassword; final TextInputType keyboard; final String? Function(String?)? validator;
  const _Field({required this.hint, required this.icon, required this.ctrl,
      this.isPassword = false, this.keyboard = TextInputType.text, this.validator});
  @override State<_Field> createState() => _FieldState();
}
class _FieldState extends State<_Field> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.ctrl, obscureText: widget.isPassword && _obscure,
    keyboardType: widget.keyboard, validator: widget.validator,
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
      errorStyle: const TextStyle(fontFamily: "Poppins", fontSize: 10, color: Color(0xFFFFCDD2)),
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
