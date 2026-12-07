import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

class MindUpLogo extends StatelessWidget {
  const MindUpLogo({super.key, this.size = 56, this.showName = true});
  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(size * 0.3),
            boxShadow: AppColors.softShadow,
          ),
          child: Icon(Icons.psychology_rounded,
              color: Colors.white, size: size * 0.62),
        ),
        if (showName) ...[
          const SizedBox(width: 12),
          Text('MindUp',
              style: GoogleFonts.poppins(
                  fontSize: size * 0.55,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deep)),
        ],
      ],
    );
  }
}
