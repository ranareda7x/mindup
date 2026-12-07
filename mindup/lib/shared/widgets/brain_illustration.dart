import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Simple purple brain / neural-network illustration drawn with CustomPaint.
class BrainIllustration extends StatelessWidget {
  const BrainIllustration({super.key, this.size = 240});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BrainPainter()),
    );
  }
}

class _BrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          AppColors.lightLavender,
          AppColors.lightLavender.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
        c, r * 0.72, Paint()..color = Colors.white.withValues(alpha: 0.75));

    final fill = Paint()
      ..shader = AppColors.gradient
          .createShader(Rect.fromCircle(center: c, radius: r * 0.62));
    for (final dir in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(c.dx + dir * w * 0.12, c.dy),
            width: w * 0.42,
            height: h * 0.5),
        fill,
      );
    }

    final fold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.013
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.8);
    canvas.drawLine(Offset(c.dx, c.dy - h * 0.22),
        Offset(c.dx, c.dy + h * 0.22), fold);
    for (final d in [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(c.dx + d * w * 0.04, c.dy - h * 0.12)
        ..quadraticBezierTo(c.dx + d * w * 0.16, c.dy - h * 0.2,
            c.dx + d * w * 0.24, c.dy - h * 0.08)
        ..moveTo(c.dx + d * w * 0.05, c.dy + h * 0.02)
        ..quadraticBezierTo(c.dx + d * w * 0.2, c.dy - h * 0.06,
            c.dx + d * w * 0.27, c.dy + h * 0.06)
        ..moveTo(c.dx + d * w * 0.04, c.dy + h * 0.14)
        ..quadraticBezierTo(c.dx + d * w * 0.15, c.dy + h * 0.07,
            c.dx + d * w * 0.22, c.dy + h * 0.16);
      canvas.drawPath(p, fold);
    }

    final line = Paint()
      ..color = AppColors.lavender.withValues(alpha: 0.7)
      ..strokeWidth = w * 0.008;
    final node = Paint()..color = AppColors.lavender;
    final nodes = [
      Offset(c.dx - r * 0.88, c.dy - r * 0.35),
      Offset(c.dx + r * 0.82, c.dy - r * 0.5),
      Offset(c.dx + r * 0.72, c.dy + r * 0.55),
      Offset(c.dx - r * 0.72, c.dy + r * 0.6),
    ];
    for (final n in nodes) {
      canvas.drawLine(n, Offset.lerp(n, c, 0.4)!, line);
      canvas.drawCircle(n, w * 0.024, node);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
