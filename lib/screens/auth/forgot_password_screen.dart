import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/api_service.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (_emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Masukkan email kamu"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService.forgotPassword(_emailCtrl.text.trim());
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => CheckEmailScreen(email: _emailCtrl.text.trim())));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Gagal: $e"),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFB8E6C4), Color(0xFF8FD4A0), Color(0xFF5A9E6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight)),
      child: SafeArea(
        child: Stack(children: [
          // Decorative elements background
          Positioned(bottom: 60, left: -20,
            child: Icon(Icons.eco_rounded,
                size: 180, color: Colors.white.withValues(alpha: 0.15))),
          Positioned(bottom: 120, right: -30,
            child: Icon(Icons.star_rounded,
                size: 120, color: Colors.white.withValues(alpha: 0.1))),

          // Main content
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.arrow_back_ios_rounded,
                        color: Color(0xFF2D5A3D), size: 18))),
                const SizedBox(height: 32),

                // Title
                const Text("Atur Ulang\nKata Sandi!",
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 32, fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A1F), height: 1.2))
                  .animate().fadeIn().slideX(begin: -0.2),
                const SizedBox(height: 12),
                const Text(
                    "Masukkan alamat email yang tertaut dengan\nakun RoomRise dan RoomRise akan mengirimkan\nemail dengan instruksi untuk mengatur ulang\nkata sandi Anda.",
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 13, color: Color(0xFF4A7C59), height: 1.5))
                  .animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 40),

                // Email field
                const Text("Email",
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 13, fontWeight: FontWeight.w500,
                        color: Color(0xFF2D5A3D))),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8))),
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontFamily: "Poppins", fontSize: 14),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.email_outlined,
                          color: Color(0xFF4A7C59), size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14)))),
                const SizedBox(height: 24),

                // Submit button
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B3A1F),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0),
                    icon: _loading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 18),
                    label: const Text("Kirim Instruksi",
                        style: TextStyle(fontFamily: "Poppins",
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: Colors.white)))),

                const SizedBox(height: 200),
                // Footer
                Center(child: const Text("RoomRise ada untuk Tumbuh Bersama",
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 12, color: Color(0xFF2D5A3D)))),
              ],
            ),
          ),
        ]),
      ),
    ),
  );
}

// Check Email Screen
class CheckEmailScreen extends StatelessWidget {
  final String email;
  const CheckEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFB8E6C4), Color(0xFF8FD4A0), Color(0xFF5A9E6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight)),
      child: SafeArea(
        child: Stack(children: [
          // Decorative circles background
          Positioned(top: 40, left: 20,
            child: Container(width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.15)))),
          Positioned(top: 100, right: 30,
            child: Container(width: 50, height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1)))),
          Positioned(bottom: 150, left: 40,
            child: Container(width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1)))),
          Positioned(bottom: 200, right: 20,
            child: Container(width: 90, height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08)))),

          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                const Text("Periksa email Anda!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 28, fontWeight: FontWeight.w700,
                        color: Color(0xFF1B3A1F)))
                  .animate().fadeIn().slideY(begin: -0.2),
                const SizedBox(height: 12),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(fontFamily: "Poppins",
                        fontSize: 14, color: Color(0xFF4A7C59)),
                    children: [
                      const TextSpan(
                          text: "RoomRise telah mengirim anda instruksi\npengaturan ulang kata sandi akun kepada\n"),
                      TextSpan(text: email,
                          style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2D5A3D))),
                    ])).animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 48),

                // Email illustration
                Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D5A3D).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20)),
                  child: Stack(alignment: Alignment.center, children: [
                    // Envelope body
                    Container(
                      width: 160, height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D5A3D),
                        borderRadius: BorderRadius.circular(12))),
                    // Envelope flap
                    Positioned(top: 40,
                      child: CustomPaint(
                        size: const Size(160, 60),
                        painter: _EnvelopePainter())),
                    // Mascot peeking
                    Positioned(top: 20,
                      child: Container(
                        width: 70, height: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A9E6A),
                          borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.home_rounded,
                            color: Colors.white, size: 40))),
                    // Stars
                    Positioned(top: 15, right: 25,
                      child: Icon(Icons.star_rounded,
                          color: Colors.white.withValues(alpha: 0.8), size: 16)),
                    Positioned(top: 25, left: 20,
                      child: Icon(Icons.star_rounded,
                          color: Colors.white.withValues(alpha: 0.6), size: 12)),
                  ])).animate(delay: 200.ms).fadeIn().scale(
                    begin: const Offset(0.8, 0.8)),
                const SizedBox(height: 48),

                // Buka Email button — buka app email di HP
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate ke reset password screen
                      Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ResetPasswordScreen(email: email)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B3A1F),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0),
                    child: const Text("Buka email",
                        style: TextStyle(fontFamily: "Poppins",
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: Colors.white)))),
                const SizedBox(height: 32),

                // Footer
                const Text("RoomRise ada untuk Tumbuh Bersama",
                    style: TextStyle(fontFamily: "Poppins",
                        fontSize: 12, color: Color(0xFF2D5A3D))),
              ],
            ),
          ),
        ]),
      ),
    ),
  );
}

class _EnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A9E6A)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(_) => false;
}