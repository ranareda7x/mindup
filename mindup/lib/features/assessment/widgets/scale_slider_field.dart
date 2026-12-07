import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/feature_config.dart';
import '../../../core/theme/app_colors.dart';
import 'question_card.dart';

/// Slider that starts "not set": a value only exists once the user touches it.
class ScaleSliderField extends StatelessWidget {
  const ScaleSliderField({
    super.key,
    required this.title,
    required this.spec,
    required this.value,
    required this.onChanged,
    this.help,
    this.showError = false,
  });

  final String title;
  final String? help;
  final ScaleSpec spec;
  final double? value;
  final ValueChanged<double> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final isSet = value != null;
    return QuestionCard(
      title: title,
      help: help,
      errorText: showError && !isSet ? 'Please choose an answer.' : null,
      child: Column(
        children: [
          Text(
            isSet ? spec.format(value!) : 'Tap or drag to answer',
            style: GoogleFonts.poppins(
              fontSize: isSet ? 26 : 14,
              fontWeight: isSet ? FontWeight.w700 : FontWeight.w500,
              color: isSet ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          Slider(
            value: (value ?? spec.min).clamp(spec.min, spec.max).toDouble(),
            min: spec.min,
            max: spec.max,
            divisions: spec.divisions,
            inactiveColor: AppColors.lightLavender,
            activeColor: isSet ? AppColors.primary : AppColors.lavender,
            onChangeStart: (v) {
              if (!isSet) onChanged(v);
            },
            onChanged: onChanged,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(spec.minLabel.isEmpty ? spec.format(spec.min) : spec.minLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 11.5, color: AppColors.textSecondary)),
              Text(spec.maxLabel.isEmpty ? spec.format(spec.max) : spec.maxLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
