import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.strong = false,
  });

  final String text;
  final IconData icon;

  /// true = dark filled banner (used for MOCK warnings).
  final bool strong;

  factory NoticeBanner.disclaimer() => const NoticeBanner(
      text: AppStrings.disclaimer, icon: Icons.health_and_safety_outlined);

  factory NoticeBanner.mock() => const NoticeBanner(
      text: AppStrings.mockBanner,
      icon: Icons.science_outlined,
      strong: true);

  @override
  Widget build(BuildContext context) {
    final fg = strong ? Colors.white : AppColors.deep;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: strong ? AppColors.deep : AppColors.lightLavender,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.poppins(fontSize: 12, height: 1.45, color: fg)),
          ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.filled = false, this.icon});
  final String label;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.deep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.lightLavender,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}
