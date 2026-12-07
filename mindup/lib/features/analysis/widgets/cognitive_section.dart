import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/feature_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/analysis_model.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../../state/assessment_session.dart';
import 'mini_bar_chart.dart';

class CognitiveSection extends StatelessWidget {
  const CognitiveSection({super.key, required this.session, required this.analysis});
  final AssessmentSession session;
  final AnalysisResult analysis;

  CognitiveIndicator? _indicator(String key) {
    for (final i in analysis.cognitive) {
      if (i.key == key) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = session.stroop;
    final n = session.nBack;
    final p = session.pvt;
    final e = session.emotion;
    return Column(
      children: [
        const NoticeBanner(
          icon: Icons.sports_esports_outlined,
          text:
              '“Measured” values come directly from your game play. “Model insight” '
              'labels, when shown, come from the analysis backend.',
        ),
        const SizedBox(height: 12),
        if (s != null)
          _MetricCard(
            title: 'Attention Performance',
            subtitle: 'Stroop Test',
            icon: Icons.palette_rounded,
            indicator: _indicator('attention'),
            progress: s.accuracyPercent / 100,
            progressLabel: 'Accuracy ${s.accuracyPercent.toStringAsFixed(0)}%',
            facts: [
              'Avg reaction ${FeatureConfig.stroopRtUnit == TimeUnit.milliseconds ? s.avgReactionMs.toStringAsFixed(0) : (s.avgReactionMs / 1000).toStringAsFixed(2)} ${FeatureConfig.stroopRtUnit.label}',
              '${s.correctAnswers}/${s.totalQuestions} correct',
            ],
            chart: MiniBarChart(
                values: s.reactionTimesMs,
                caption: 'Reaction time per word (ms)'),
          ),
        if (n != null)
          _MetricCard(
            title: 'Working Memory Performance',
            subtitle: 'N-Back (${n.level}-back)',
            icon: Icons.grid_view_rounded,
            indicator: _indicator('working_memory'),
            progress: n.accuracyPercent / 100,
            progressLabel: 'Accuracy ${n.accuracyPercent.toStringAsFixed(0)}%',
            facts: [
              '${n.correctAnswers}/${n.totalTrials} correct',
              '${(n.completionTimeMs / 1000).toStringAsFixed(1)} s total',
            ],
          ),
        if (p != null)
          _MetricCard(
            title: 'Reaction Time',
            subtitle: 'Psychomotor Vigilance Task',
            icon: Icons.bolt_rounded,
            indicator: _indicator('reaction_time'),
            headline: '${p.avgReactionMs.toStringAsFixed(0)} ms average',
            facts: [
              'Fastest ${p.fastestMs} ms',
              'Slowest ${p.slowestMs} ms',
              '${p.errors} early · ${p.missed} missed',
            ],
            chart: MiniBarChart(
                values: p.reactionTimesMs, caption: 'Reaction time per round (ms)'),
          ),
        if (e != null)
          _MetricCard(
            title: 'Cognitive Game Performance',
            subtitle: 'Emotion Regulation Activity',
            icon: Icons.favorite_rounded,
            indicator: _indicator('game_performance'),
            progress: e.scorePercent / 100,
            progressLabel: 'Score ${e.score}/${e.maxScore}',
            facts: ['${e.totalQuestions} situations completed'],
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.facts,
    this.indicator,
    this.progress,
    this.progressLabel,
    this.headline,
    this.chart,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> facts;
  final CognitiveIndicator? indicator;
  final double? progress;
  final String? progressLabel;
  final String? headline;
  final Widget? chart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: AppColors.lightLavender,
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deep)),
                      Text(subtitle,
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, children: [
              const Pill('Measured in game', icon: Icons.sports_esports_outlined),
              if (indicator?.performanceLabel != null)
                Pill('Model insight: ${indicator!.performanceLabel}',
                    filled: true, icon: Icons.auto_awesome_rounded),
            ]),
            const SizedBox(height: 12),
            if (headline != null)
              Text(headline!,
                  style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deep)),
            if (progress != null) ...[
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress!.clamp(0.0, 1.0).toDouble(),
                        minHeight: 10,
                        backgroundColor: AppColors.lightLavender,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(progressLabel ?? '',
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                for (final f in facts)
                  Text(f,
                      style: GoogleFonts.poppins(
                          fontSize: 12.5, color: AppColors.textSecondary)),
              ],
            ),
            if (indicator?.description != null) ...[
              const SizedBox(height: 8),
              Text(indicator!.description!,
                  style: GoogleFonts.poppins(fontSize: 12.5, height: 1.45)),
            ],
            if (chart != null) ...[const SizedBox(height: 12), chart!],
          ],
        ),
      ),
    );
  }
}
