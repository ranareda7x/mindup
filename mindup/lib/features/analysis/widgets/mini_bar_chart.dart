import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';

/// Tiny bar chart of real measured values (e.g. per-trial reaction times).
class MiniBarChart extends StatelessWidget {
  const MiniBarChart(
      {super.key, required this.values, required this.caption, this.height = 56});
  final List<int> values;
  final String caption;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _BarPainter(values)),
        ),
        const SizedBox(height: 4),
        Text(caption,
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.values);
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = values.reduce((a, b) => a > b ? a : b).toDouble();
    if (maxV <= 0) return;
    final n = values.length;
    final gap = 3.0;
    final barW = ((size.width - gap * (n - 1)) / n).clamp(2.0, 28.0).toDouble();
    final totalW = barW * n + gap * (n - 1);
    final startX = (size.width - totalW) / 2;
    final paint = Paint()..color = AppColors.primary;
    for (var i = 0; i < n; i++) {
      final h = (values[i] / maxV) * size.height;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(startX + i * (barW + gap), size.height - h, barW, h),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) => old.values != values;
}
