import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../services/local_streak_service.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});
  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  List<Map<String, dynamic>> _vouchers = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final vouchers = await LocalStreakService.getAllVouchers();
    setState(() {
      _vouchers = vouchers;
      _loading = false;
    });
  }

  Future<void> _markUsed(String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Tandai Sudah Dipakai?",
            style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600)),
        content: const Text("Lakukan ini setelah pemilik kos/toko sudah memverifikasi dan memberikan rewardnya.",
            style: TextStyle(fontFamily: "Poppins", fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal", style: TextStyle(fontFamily: "Poppins"))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text("Ya, Sudah Dipakai", style: TextStyle(fontFamily: "Poppins", color: Colors.white))),
        ],
      ),
    );
    if (confirm == true) {
      await LocalStreakService.markVoucherUsed(code);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: const Text("Voucher Saya"), backgroundColor: Colors.white, elevation: 0,
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _vouchers.isEmpty
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.confirmation_number_outlined, size: 64, color: AppColors.lightGray),
                const SizedBox(height: 16),
                const Text("Belum ada voucher",
                    style: TextStyle(fontFamily: "Poppins", color: AppColors.textSecondary, fontSize: 15)),
                const SizedBox(height: 8),
                const Text("Klaim reward di Reward Hub untuk dapat voucher",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: "Poppins", color: AppColors.textSecondary, fontSize: 13)),
              ]))
            : RefreshIndicator(
                onRefresh: _load, color: AppColors.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _vouchers.length,
                  itemBuilder: (ctx, i) {
                    final v = _vouchers[i];
                    final code = v['code'] as String;
                    final rewardName = v['rewardName'] as String;
                    final cost = v['cost'] as int;
                    final used = v['used'] as bool;
                    final claimedAt = DateTime.parse(v['claimedAt'] as String);
                    final dateStr = DateFormat('d MMM yyyy, HH:mm').format(claimedAt);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: used ? AppColors.lightGray : AppColors.primary.withValues(alpha: 0.3)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Expanded(child: Text(rewardName,
                              style: const TextStyle(fontFamily: "Poppins", fontSize: 14, fontWeight: FontWeight.w600))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: used
                                    ? AppColors.textSecondary.withValues(alpha: 0.12)
                                    : AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8)),
                            child: Text(used ? "Sudah Dipakai" : "Aktif",
                                style: TextStyle(fontFamily: "Poppins", fontSize: 10, fontWeight: FontWeight.w600,
                                    color: used ? AppColors.textSecondary : AppColors.success))),
                        ]),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                              color: used
                                  ? AppColors.lightGray.withValues(alpha: 0.3)
                                  : AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12)),
                          child: Center(child: Text(code,
                              style: TextStyle(fontFamily: "Poppins", fontSize: 22, fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                  color: used ? AppColors.textSecondary : AppColors.primary))),
                        ),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text("Diklaim: $dateStr",
                              style: const TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.textSecondary)),
                          Text("-$cost Koin",
                              style: const TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.error)),
                        ]),
                        if (!used) ...[
                          const SizedBox(height: 12),
                          SizedBox(width: double.infinity, child: OutlinedButton(
                            onPressed: () => _markUsed(code),
                            style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: const Text("Tandai Sudah Dipakai",
                                style: TextStyle(fontFamily: "Poppins", fontSize: 12,
                                    color: AppColors.primary, fontWeight: FontWeight.w600)),
                          )),
                        ],
                      ]),
                    ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideY(begin: 0.1);
                  },
                ),
              ),
  );
}