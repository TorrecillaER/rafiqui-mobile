import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CircularIllustration extends StatelessWidget {
  final Widget centerIcon;
  final List<FloatingIcon> floatingIcons;

  const CircularIllustration({
    super.key,
    required this.centerIcon,
    this.floatingIcons = const [],
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dashed circle
          CustomPaint(
            size: const Size(220, 220),
            painter: DashedCirclePainter(
              color: AppColors.secondary.withValues(alpha: 0.5),
            ),
          ),
          // Center card with icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(child: centerIcon),
          ),
          // Floating icons
          ...floatingIcons.map((icon) => Positioned(
            left: icon.left,
            right: icon.right,
            top: icon.top,
            bottom: icon.bottom,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: icon.backgroundColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: icon.backgroundColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon.icon,
                color: Colors.white,
                size: 22,
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class FloatingIcon {
  final IconData icon;
  final Color backgroundColor;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  FloatingIcon({
    required this.icon,
    required this.backgroundColor,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });
}

class DashedCirclePainter extends CustomPainter {
  final Color color;

  DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    const dashWidth = 8.0;
    const dashSpace = 8.0;
    double startAngle = 0;

    final circumference = 2 * math.pi * radius;
    final dashCount = (circumference / (dashWidth + dashSpace)).floor();
    final adjustedDashSpace = (circumference - (dashCount * dashWidth)) / dashCount;
    final anglePerDash = (dashWidth / circumference) * 2 * math.pi;
    final anglePerSpace = (adjustedDashSpace / circumference) * 2 * math.pi;

    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        anglePerDash,
        false,
        paint,
      );
      startAngle += anglePerDash + anglePerSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
