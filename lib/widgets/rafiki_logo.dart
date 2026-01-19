import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class RafikiLogo extends StatelessWidget {
  final double size;

  const RafikiLogo({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: AppShadows.medium,
      ),
      padding: EdgeInsets.all(size * 0.15),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
      ),
    );
  }
}
