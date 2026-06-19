import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HouseMascot extends StatelessWidget {
  final double size;
  const HouseMascot({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        'assets/images/house_mascot.svg',
        width: size,
        height: size,
      ),
    );
  }
}
