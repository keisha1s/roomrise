import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../widgets/house_mascot.dart';
class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}
class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _loading = false;
  bool get _minLength => _passwordCtrl.text.length >= 8;
  bool get _hasUpper => _passwordCtrl.text.contains(RegExp(r'[A-Z]'));
  bool get _hasLower => _passwordCtrl.text.contains(RegExp(r'[a-z]'));
  bool get _hasNumber => _passwordCtrl.text.contains(RegExp(r'[0-9]'));
  bool get _hasSymbol => _passwordCtrl.text.contains(RegExp(r'[!@#\$%\^&\*]'));
  bool get _passwordMatch =>
      _passwordCtrl.text == _confirmCtrl.text && _confirmCtrl.text.isNotEmpty;
  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
  Future<void> _submit() async {
    if (!_minLength || !_hasUpper || !_hasLower || !_hasNumber || !_hasSymbol) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Password tidak memenuhi syarat"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating));
      return;
    }
    if (!_passwordMatch) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Kedua kata sandi harus sesuai"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating));
      return;
    }
    final otp = await _askOtp();
    if (otp == null || otp.isEmpty) return;

    // DEBUG: lihat data persis yang akan dikirim ke backend
    print('RESET PASSWORD DEBUG - email: "${widget.email}" (length: ${widget.email.length})');
    print('RESET PASSWORD DEBUG - otp: "$otp" (length: ${otp.length})');

    setState(() => _loading = true);
    try {
      await ApiService.resetPassword(
        email: widget.email,
        otp: otp,
        newPassword: _passwordCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Password berhasil diubah!"),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating));
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      print('RESET PASSWORD ERROR: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Gagal: $e"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  Future<String?> _askOtp() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Kode Verifikasi",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Masukkan kode 6 digit yang dikirim ke email kamu",
              style: TextStyle(fontFamily: "Poppins", fontSize: 13)),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            maxLength: 6,
            keyboardType: TextInputType.text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: "Poppins",
                fontSize: 22, letterSpacing: 8),
            decoration: InputDecoration(
              counterText: "",
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none)),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal",
                style: TextStyle(fontFamily: "Poppins"))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text("Verifikasi",
                style: TextStyle(fontFamily: "Poppins", color: Colors.white))),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF8FD4A0),
            Color(0xFF5A9E6E),
            Color(0xFF3A7D52),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter)),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 32),
              HouseMascot(size: 110)
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut)
                .fadeIn(),
              const SizedBox(height: 20),
              const Text("Buat Kata Sandi Baru!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: "Poppins",
                      fontSize: 26, fontWeight: FontWeight.w700,
                      color: Colors.white))
                .animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 8),
              const Text(
                  "Kata sandi baru Anda harus berbeda dengan\nkata sandi sebelumnya yang telah digunakan",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: "Poppins",
                      fontSize: 13, color: Colors.white70, height: 1.5))
                .animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 32),
              _buildField(
                controller: _passwordCtrl,
                label: "Kata Sandi",
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                showPassword: _showPassword,
                onToggle: () => setState(() => _showPassword = !_showPassword),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  _Requirement(text: "Minimal 8 karakter", met: _minLength),
                  _Requirement(text: "Mengandung huruf besar (A-Z)", met: _hasUpper),
                  _Requirement(text: "Mengandung huruf kecil (a-z)", met: _hasLower),
                  _Requirement(text: "Mengandung angka (0-9)", met: _hasNumber),
                  _Requirement(text: "Mengandung simbol (!@#\$%^&*)", met: _hasSymbol),
                ])).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),
              _buildField(
                controller: _confirmCtrl,
                label: "Konfirmasi Kata Sandi",
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                showPassword: _showConfirm,
                onToggle: () => setState(() => _showConfirm = !_showConfirm),
              ),
              const SizedBox(height: 6),
              Text(
                "Kedua kata sandi harus sesuai.",
                style: TextStyle(fontFamily: "Poppins", fontSize: 12,
                    color: _confirmCtrl.text.isNotEmpty && !_passwordMatch
                        ? Colors.redAccent
                        : Colors.white70)),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B3A1F),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    elevation: 0),
                  child: _loading
                      ? const SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text("Atur Ulang Kata Sandi",
                          style: TextStyle(fontFamily: "Poppins",
                              fontSize: 16, fontWeight: FontWeight.w600,
                              color: Colors.white))))
                .animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 40),
              const Text("RoomRise ada untuk Tumbuh Bersama",
                  style: TextStyle(fontFamily: "Poppins",
                      fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool showPassword = false,
    VoidCallback? onToggle,
  }) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontFamily: "Poppins",
          fontSize: 13, fontWeight: FontWeight.w500,
          color: Colors.white)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30)),
        child: TextField(
          controller: controller,
          obscureText: isPassword && !showPassword,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontFamily: "Poppins", fontSize: 14,
              color: Color(0xFF1B3A1F)),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF4A7C59), size: 20),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                        color: const Color(0xFF4A7C59), size: 20),
                    onPressed: onToggle)
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14))),
      ),
    ]);
}
class _Requirement extends StatelessWidget {
  final String text;
  final bool met;
  const _Requirement({required this.text, required this.met});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      Icon(met ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
          size: 16,
          color: met ? Colors.white : Colors.white38),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(fontFamily: "Poppins", fontSize: 12,
          color: met ? Colors.white : Colors.white38)),
    ]),
  );
}