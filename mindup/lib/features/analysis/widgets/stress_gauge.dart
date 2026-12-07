import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';

/// Semicircle gauge. Only drawn when the backend supplies the scale bounds;
/// otherwise the plain value is shown (thresholds belong to the backend).
class StressGauge extends StatelessWidget {
  const StressGauge({super.key, required this.value, this.min, this.max});
  final double value;
  final double? min;
  final double? max;

  String _fmt(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final lo = min;
    final hi = max;
    if (lo == null || hi == null || hi <= lo) {
      return Center(
        child: Text(_fmt(value),
            style: GoogleFonts.poppins(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                color: AppColors.deep)),
      );
    }
    final frac = ((value - lo) / (hi - lo)).clamp(0.0, 1.0).toDouble();
    return Center(
      child: SizedBox(
        width: 260,
        height: 150,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _GaugePainter(frac))),
            Align(
              alignment: const Alignment(0, 0.85),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_fmt(value),
                      style: GoogleFonts.poppins(
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deep,
                          height: 1.1)),
                  Text('scale ${_fmt(lo)} – ${_fmt(hi)}',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.frac);
  final double frac;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 14);
    final radius = size.width / 2 - 20;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = AppColors.lightLavender;
    canvas.drawArc(rect, math.pi, math.pi, false, track);

    if (frac > 0) {
      final prog = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
                colors: [AppColors.lavender, AppColors.deep])
            .createShader(rect);
      canvas.drawArc(rect, math.pi, math.pi * frac, false, prog);
    }

    final angle = math.pi + math.pi * frac;
    final p = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(p, 11, Paint()..color = Colors.white);
    canvas.drawCircle(
        p,
        11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.frac != frac;
}
