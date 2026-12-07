import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/analysis_model.dart';
import '../../../shared/widgets/app_card.dart';

TextStyle _body([Color? c]) =>
    GoogleFonts.poppins(fontSize: 13.5, height: 1.5, color: c);

/// Class probabilities + confidence of the ML model.
class ConfidenceBars extends StatelessWidget {
  const ConfidenceBars({super.key, required this.analysis});
  final AnalysisResult analysis;

  @override
  Widget build(BuildContext context) {
    if (analysis.probabilities.isEmpty) return const SizedBox.shrink();
    const order = ['Low', 'Medium', 'High'];
    final keys = [
      ...order.where(analysis.probabilities.containsKey),
      ...analysis.probabilities.keys.where((k) => !order.contains(k)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (analysis.confidence != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
                'Model confidence: ${(analysis.confidence! * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deep)),
          ),
        for (final k in keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              SizedBox(
                  width: 64,
                  child: Text(k, style: GoogleFonts.poppins(fontSize: 12))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: analysis.probabilities[k]!.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.lightLavender,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                  width: 38,
                  child: Text(
                      '${(analysis.probabilities[k]! * 100).toStringAsFixed(0)}%',
                      textAlign: TextAlign.right,
                      style: GoogleFonts.poppins(fontSize: 12))),
            ]),
          ),
      ],
    );
  }
}

class CognitiveSummary extends StatelessWidget {
  const CognitiveSummary({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: AppColors.lightLavender,
        shadow: false,
        child: Text(text, style: _body(AppColors.deep)),
      ),
    );
  }
}

class StrengthsWeaknesses extends StatelessWidget {
  const StrengthsWeaknesses({super.key, required this.analysis});
  final AnalysisResult analysis;

  Widget _block(String title, IconData icon, List<String> items) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deep)),
              ]),
              const SizedBox(height: 8),
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• ', style: _body()),
                      Expanded(child: Text(i, style: _body())),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        if (analysis.strengths.isNotEmpty)
          _block('Strengths', Icons.thumb_up_alt_rounded, analysis.strengths),
        if (analysis.weaknesses.isNotEmpty)
          _block('Areas to improve', Icons.trending_up_rounded,
              analysis.weaknesses),
      ]);
}

class RecommendedGames extends StatelessWidget {
  const RecommendedGames({super.key, required this.items});
  final List<GameSuggestion> items;

  // Informational only: replaying a game would invalidate the current analysis.
  static (String, IconData)? _info(String g) {
    switch (g) {
      case 'stroop':
        return ('Stroop Test', Icons.palette_rounded);
      case 'n_back':
        return ('N-Back', Icons.grid_view_rounded);
      case 'pvt':
        return ('Reaction Time', Icons.bolt_rounded);
      case 'emotion_regulation':
        return ('Emotion Regulation', Icons.favorite_rounded);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (final g in items)
        if (_info(g.game) case final info?)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.lightLavender,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(info.$2, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.$1,
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deep)),
                        const SizedBox(height: 4),
                        Text(g.reason, style: _body()),
                        if (g.frequency != null) ...[
                          const SizedBox(height: 4),
                          Text(g.frequency!,
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    ]);
  }
}

class DailyPlan extends StatelessWidget {
  const DailyPlan({super.key, required this.items});
  final List<PlanItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(items[i].timeBlock,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            items[i].durationMinutes == null
                                ? items[i].activity
                                : '${items[i].activity} · ${items[i].durationMinutes} min',
                            style: _body(AppColors.deep)
                                .copyWith(fontWeight: FontWeight.w500)),
                        if (items[i].purpose != null)
                          Text(items[i].purpose!,
                              style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
