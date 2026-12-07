import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/notice_banner.dart';
import '../../state/assessment_session.dart';
import '../analysis/analysis_screen.dart';
import 'emotion_regulation/emotion_regulation_screen.dart';
import 'n_back/n_back_screen.dart';
import 'reaction_time/reaction_time_screen.dart';
import 'stroop/stroop_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AssessmentSession>();

    final games = <_GameInfo>[
      _GameInfo(
        name: 'Stroop Test',
        icon: Icons.palette_rounded,
        description:
            'Name the ink colour, not the word. Measures selective attention and cognitive control.',
        duration: '1 min',
        done: s.stroop != null,
        summary: s.stroop == null
            ? null
            : 'Accuracy ${s.stroop!.accuracyPercent.toStringAsFixed(0)}% · '
                '${s.stroop!.avgReactionMs.toStringAsFixed(0)} ms avg',
        page: const StroopScreen(),
      ),
      _GameInfo(
        name: 'N-Back',
        icon: Icons.grid_view_rounded,
        description:
            'Spot letters that match an earlier one. Measures working memory.',
        duration: '1–2 min',
        done: s.nBack != null,
        summary: s.nBack == null
            ? null
            : 'Accuracy ${s.nBack!.accuracyPercent.toStringAsFixed(0)}% · '
                '${s.nBack!.level}-back',
        page: const NBackScreen(),
      ),
      _GameInfo(
        name: 'Reaction Time (PVT)',
        icon: Icons.bolt_rounded,
        description:
            'Tap as soon as the signal appears. Measures reaction speed and sustained attention.',
        duration: '1 min',
        done: s.pvt != null,
        summary: s.pvt == null
            ? null
            : '${s.pvt!.avgReactionMs.toStringAsFixed(0)} ms avg · '
                '${s.pvt!.errors} early · ${s.pvt!.missed} missed',
        page: const ReactionTimeScreen(),
      ),
      _GameInfo(
        name: 'Emotion Regulation Activity',
        icon: Icons.favorite_rounded,
        description:
            'Choose coping strategies for everyday situations and get instant feedback.',
        duration: '2 min',
        done: s.emotion != null,
        summary: s.emotion == null
            ? null
            : 'Score ${s.emotion!.score}/${s.emotion!.maxScore}',
        page: const EmotionRegulationScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Cognitive Games')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Text('Choose Your Game',
                        style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deep)),
                    const SizedBox(height: 6),
                    Text(
                      'Challenge your mind and complete the cognitive activities to discover your performance.',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Pill('${s.completedGames} of 4 completed',
                            filled: s.allGamesDone, icon: Icons.flag_rounded),
                        const SizedBox(width: 8),
                        const Text('Play in any order',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final g in games) _GameCard(info: g),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: s.allGamesDone
                    ? 'View My Analysis'
                    : 'Complete all 4 games to continue',
                icon: s.allGamesDone ? Icons.insights_rounded : Icons.lock_outline_rounded,
                onPressed: s.allGamesDone
                    ? () => AppNav.push(context, const AnalysisScreen())
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameInfo {
  final String name;
  final IconData icon;
  final String description;
  final String duration;
  final bool done;
  final String? summary;
  final Widget page;
  const _GameInfo({
    required this.name,
    required this.icon,
    required this.description,
    required this.duration,
    required this.done,
    required this.summary,
    required this.page,
  });
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.info});
  final _GameInfo info;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        borderColor: info.done ? AppColors.primary : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(info.icon, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info.name,
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deep)),
                      const SizedBox(height: 4),
                      Text(info.description,
                          style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              height: 1.45,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Pill(info.duration, icon: Icons.timer_outlined),
                info.done
                    ? const Pill('Completed',
                        filled: true, icon: Icons.check_circle_rounded)
                    : const Pill('Not completed', icon: Icons.radio_button_unchecked),
              ],
            ),
            if (info.summary != null) ...[
              const SizedBox(height: 8),
              Text(info.summary!,
                  style: GoogleFonts.poppins(
                      fontSize: 12.5, color: AppColors.deep)),
            ],
            const SizedBox(height: 12),
            info.done
                ? SecondaryButton(
                    label: 'Play again',
                    icon: Icons.replay_rounded,
                    onPressed: () => AppNav.push(context, info.page))
                : PrimaryButton(
                    label: 'Start Game',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => AppNav.push(context, info.page)),
          ],
        ),
      ),
    );
  }
}
