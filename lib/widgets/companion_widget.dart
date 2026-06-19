import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CompanionWidget extends StatelessWidget {
  final String stage;
  final double size;
  const CompanionWidget({super.key, required this.stage, this.size = 120});

  IconData _icon() {
    switch (stage) {
      case "sprout": return Icons.grass;
      case "small_plant": return Icons.park;
      case "blooming": return Icons.local_florist;
      case "giant_tree": return Icons.forest;
      default: return Icons.spa;
    }
  }

  Color _color() {
    switch (stage) {
      case "sprout": return const Color(0xFF66BB6A);
      case "small_plant": return const Color(0xFF43A867);
      case "blooming": return const Color(0xFFE91E8C);
      case "giant_tree": return const Color(0xFF2E7D32);
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [_color().withValues(alpha: 0.3), _color().withValues(alpha: 0.6)],
        begin: Alignment.topLeft, end: Alignment.bottomRight),
      shape: BoxShape.circle,
    ),
    child: Icon(_icon(), size: size * 0.55, color: _color()),
  );
}
