import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.title,
    required this.child,
    this.help,
    this.errorText,
  });

  final String title;
  final String? help;
  final String? errorText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        borderColor: errorText == null ? null : AppColors.error,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deep)),
            if (help != null) ...[
              const SizedBox(height: 4),
              Text(help!,
                  style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.textSecondary)),
            ],
            const SizedBox(height: 14),
            child,
            if (errorText != null) ...[
              const SizedBox(height: 8),
              Text(errorText!,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.error)),
            ],
          ],
        ),
      ),
    );
  }
}
