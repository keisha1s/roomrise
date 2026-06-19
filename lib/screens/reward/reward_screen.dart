import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_colors.dart';
import '../../services/local_streak_service.dart';
import 'voucher_screen.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});
  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  int _myCoins = 0;
  int _totalUsage = 0;
  bool _loading = true;
  Set<String> _unusedRewardIds = {};

  final List<Map<String, dynamic>> _rewards = const [
    {"id": "1", "name": "Diskon Jilid/Scan Dokumen", "description": "Potongan biaya jilid & scan tugas", "cost": 15, "icon": Icons.description_rounded, "color": 0xFF6366F1},
    {"id": "2", "name": "Diskon Fotocopy/Print Tugas", "description": "Potongan harga fotocopy & print", "cost": 20, "icon": Icons.print_rounded, "color": 0xFF22C55E},
    {"id": "3", "name": "Voucher Cuci Sepatu", "description": "Diskon cuci sepatu kiloan", "cost": 35, "icon": Icons.cleaning_services_rounded, "color": 0xFFF97316},
    {"id": "4", "name": "Stationery Set", "description": "Pulpen, sticky note, dan stabilo", "cost": 40, "icon": Icons.edit_rounded, "color": 0xFFEC4899},
    {"id": "5", "name": "Voucher Pulsa/Kuota 5GB", "description": "Pulsa atau kuota data 5GB", "cost": 50, "icon": Icons.sim_card_rounded, "color": 0xFF4CB8B8},
    {"id": "6", "name": "Tumbler/Botol Minum", "description": "Botol minum reusable", "cost": 70, "icon": Icons.local_drink_rounded, "color": 0xFF06B6D4},
    {"id": "7", "name": "Voucher Top-Up E-Wallet", "description": "Saldo GoPay/OVO/Dana Rp5.000", "cost": 80, "icon": Icons.account_balance_wallet_rounded, "color": 0xFF8B5CF6},
    {"id": "8", "name": "Power Bank Mini", "description": "Power bank kapasitas kecil", "cost": 100, "icon": Icons.battery_charging_full_rounded, "color": 0xFFEAB308},
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final coins = await LocalStreakService.getTotalCoins();
    final usage = await LocalStreakService.getTotalUsageCount();
    final vouchers = await LocalStreakService.getAllVouchers();
    final unusedIds = vouchers
        .where((v) => v['used'] == false)
        .map((v) => v['rewardId'] as String)
        .toSet();
    setState(() {
      _myCoins = coins;
      _totalUsage = usage;
      _unusedRewardIds = unusedIds;
      _loading = false;
    });
  }

  int get _level => (_totalUsage ~/ 5) + 1;
  int get _usageInCurrentLevel => _totalUsage % 5;
  double get _levelProgress => _usageInCurrentLevel / 5;

  Future<void> _claim(Map<String, dynamic> r) async {
    final cost = r["cost"] as int;
    if (_myCoins < cost) return;

    final newTotal = await LocalStreakService.addCoins(-cost);
    final code = await LocalStreakService.claimVoucher(
      rewardId: r["id"] as String,
      rewardName: r["name"] as String,
      cost: cost,
    );

    setState(() => _myCoins = newTotal);
    await _load();

    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 72, height: 72,
          decoration: BoxDecoration(
            color: Color(r["color"] as int).withValues(alpha: 0.15),
            shape: BoxShape.circle),
          child: Icon(r["icon"] as IconData,
              color: Color(r["color"] as int), size: 40)),
        const SizedBox(height: 16),
        Text("${r["name"]} berhasil diklaim!",
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: "Poppins", fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text("-$cost Koin digunakan",
            style: const TextStyle(fontFamily: "Poppins", fontSize: 13, color: AppColors.error)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3))),
          child: Column(children: [
            const Text("Kode Vouchermu", style: TextStyle(fontFamily: "Poppins",
                fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text(code, style: const TextStyle(fontFamily: "Poppins",
                fontSize: 22, fontWeight: FontWeight.w800,
                color: AppColors.primary, letterSpacing: 2)),
            const SizedBox(height: 8),
            const Text("Tunjukkan kode ini ke pemilik kos/toko",
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.textSecondary)),
          ]),
        ),
      ]),
      actions: [ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        child: const Text("Sip!", style: TextStyle(fontFamily: "Poppins", color: Colors.white)))],
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: const Text("Reward Hub"), backgroundColor: Colors.white, elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined, color: AppColors.primary),
            tooltip: "Voucher Saya",
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VoucherScreen()));
              _load();
            },
          ),
        ],
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1))),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : RefreshIndicator(
            onRefresh: _load,
            color: AppColors.primary,
            child: ListView(children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFFFFB300)]),
                  borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Container(width: 48, height: 48,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.monetization_on_rounded, color: Colors.white, size: 28)),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Koin Kamu", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.white70)),
                    Text("$_myCoins Koin",
                        style: const TextStyle(fontFamily: "Poppins", fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
                  ])),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    const Text("Tukar dengan", style: TextStyle(fontFamily: "Poppins", fontSize: 11, color: Colors.white60)),
                    const Text("hadiah seru!", style: TextStyle(fontFamily: "Poppins", fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
                  ]),
                ]),
              ).animate().fadeIn(),

              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Row(children: [
                      const Icon(Icons.military_tech_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 6),
                      Text("Level $_level", style: const TextStyle(fontFamily: "Poppins",
                          fontSize: 14, fontWeight: FontWeight.w700)),
                    ]),
                    Text("$_usageInCurrentLevel/5 pemakaian", style: const TextStyle(fontFamily: "Poppins",
                        fontSize: 12, color: AppColors.textSecondary)),
                  ]),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _levelProgress,
                      minHeight: 8,
                      backgroundColor: AppColors.lightGray,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary)),
                  ),
                ]),
              ).animate(delay: 100.ms).fadeIn(),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 0.78),
                  itemCount: _rewards.length,
                  itemBuilder: (ctx, i) {
                    final r = _rewards[i];
                    final cost = r["cost"] as int;
                    final canClaim = _myCoins >= cost;
                    final hasActiveVoucher = _unusedRewardIds.contains(r["id"]);
                    final color = Color(r["color"] as int);
                    final icon = r["icon"] as IconData;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: canClaim ? color.withValues(alpha: 0.3) : AppColors.lightGray),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 44, height: 44,
                          decoration: BoxDecoration(
                              color: canClaim ? color.withValues(alpha: 0.12) : AppColors.lightGray.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(canClaim ? icon : Icons.lock_rounded,
                              color: canClaim ? color : AppColors.textSecondary, size: canClaim ? 26 : 22)),
                        const SizedBox(height: 10),
                        Text(r["name"] as String, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: "Poppins", fontSize: 13, fontWeight: FontWeight.w600,
                                height: 1.3, color: canClaim ? AppColors.textPrimary : AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(r["description"] as String, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: "Poppins", fontSize: 11, color: AppColors.textSecondary, height: 1.3)),
                        const Spacer(),
                        if (hasActiveVoucher)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8)),
                            child: const Center(child: Text("Punya Voucher Aktif",
                                style: TextStyle(fontFamily: "Poppins", fontSize: 9,
                                    color: AppColors.warning, fontWeight: FontWeight.w600))))
                        else
                          SizedBox(width: double.infinity, height: 36,
                            child: ElevatedButton(
                              onPressed: canClaim ? () => _claim(r) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canClaim ? color : AppColors.lightGray,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 0, padding: EdgeInsets.zero),
                              child: Text("$cost Koin",
                                  style: TextStyle(fontFamily: "Poppins", fontSize: 12, fontWeight: FontWeight.w600,
                                      color: canClaim ? Colors.white : AppColors.textSecondary)),
                            )),
                      ]),
                    ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().scale(begin: const Offset(0.9, 0.9));
                  }),
              ),
            ]),
          ),
  );
}