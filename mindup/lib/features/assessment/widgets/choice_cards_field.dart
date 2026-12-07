import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/feature_config.dart';
import '../../../core/theme/app_colors.dart';
import 'question_card.dart';

class ChoiceCardsField extends StatelessWidget {
  const ChoiceCardsField({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.help,
    this.showError = false,
  });

  final String title;
  final String? help;
  final List<ChoiceOption> options;
  final Object? selected;
  final ValueChanged<Object> onSelected;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    return QuestionCard(
      title: title,
      help: help,
      errorText: showError && selected == null ? 'Please choose an answer.' : null,
      child: Column(
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                option: o,
                isSelected: o.value == selected,
                onTap: () => onSelected(o.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile(
      {required this.option, required this.isSelected, required this.onTap});
  final ChoiceOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.lightLavender : AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.lightLavender,
            width: isSelected ? 1.8 : 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(option.icon,
                    color: isSelected ? AppColors.primary : AppColors.lavender),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.label,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deep)),
                      if (option.description != null)
                        Text(option.description!,
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
