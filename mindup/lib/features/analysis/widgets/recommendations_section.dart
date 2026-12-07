import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/recommendation_model.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/notice_banner.dart';

class RecommendationsSection extends StatelessWidget {
  const RecommendationsSection({super.key, required this.items});
  final List<Recommendation> items;

  static IconData iconFor(Recommendation r) {
    final k = '${r.icon ?? ''} ${r.category ?? ''}'.toLowerCase();
    if (k.contains('sleep')) return Icons.bedtime_rounded;
    if (k.contains('focus') || k.contains('attention')) {
      return Icons.center_focus_strong_rounded;
    }
    if (k.contains('break') || k.contains('rest')) return Icons.coffee_rounded;
    if (k.contains('activity') || k.contains('exercise') || k.contains('physical')) {
      return Icons.directions_run_rounded;
    }
    if (k.contains('relax') || k.contains('breath') || k.contains('stress')) {
      return Icons.spa_rounded;
    }
    if (k.contains('train') || k.contains('memory') || k.contains('cognitive')) {
      return Icons.psychology_rounded;
    }
    return Icons.lightbulb_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const NoticeBanner(
          text: 'No recommendations were returned for this assessment.');
    }
    return Column(
      children: [
        for (final r in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(15)),
                    child: Icon(iconFor(r), color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title,
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deep)),
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          if (r.isMock) const Pill('MOCK', filled: true),
                          if (r.category != null) Pill(r.category!),
                          if (r.priority != null)
                            Pill('Priority: ${r.priority}'),
                        ]),
                        const SizedBox(height: 8),
                        Text(r.description,
                            style: GoogleFonts.poppins(
                                fontSize: 13, height: 1.5)),
                        if (r.action != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.arrow_circle_right_outlined,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(r.action!,
                                    style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primary)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
