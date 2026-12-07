import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../models/analysis_model.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/notice_banner.dart';
import '../../state/assessment_session.dart';
import '../chatbot/chatbot_screen.dart';
import 'widgets/cognitive_section.dart';
import 'widgets/insights_section.dart';
import 'widgets/recommendations_section.dart';
import 'widgets/stress_gauge.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AssessmentSession>().ensureAnalysis();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AssessmentSession>();
    return Scaffold(
      appBar: AppBar(title: const Text('Your Analysis')),
      body: SafeArea(child: _body(s)),
    );
  }

  Widget _body(AssessmentSession s) {
    switch (s.analysisStatus) {
      case AnalysisStatus.idle:
      case AnalysisStatus.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 18),
              Text('Analysing your results…',
                  style: GoogleFonts.poppins(
                      fontSize: 15, color: AppColors.deep)),
            ],
          ),
        );
      case AnalysisStatus.error:
        return _error(s);
      case AnalysisStatus.success:
        return _results(s, s.bundle!);
    }
  }

  Widget _error(AssessmentSession s) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          borderColor: AppColors.error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppColors.error, size: 34),
              const SizedBox(height: 10),
              Text('We couldn\'t complete the analysis',
                  style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deep)),
              const SizedBox(height: 8),
              Text(s.analysisError ?? 'Something went wrong.',
                  style: GoogleFonts.poppins(fontSize: 13.5, height: 1.5)),
              if (s.integrationGaps.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Integration gap – missing inputs:',
                    style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                for (final g in s.integrationGaps)
                  Text('• $g', style: GoogleFonts.poppins(fontSize: 13)),
                const SizedBox(height: 8),
                Text(
                    'No values were guessed or defaulted. Complete the missing '
                    'inputs or update the feature mapping.',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
            label: 'Try again',
            icon: Icons.refresh_rounded,
            onPressed: s.runAnalysis),
        const SizedBox(height: 10),
        SecondaryButton(
            label: 'Back to games',
            onPressed: () => Navigator.of(context).maybePop()),
      ],
    );
  }

  Widget _results(AssessmentSession s, AnalysisBundle b) {
    final a = b.analysis;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        if (b.isMock) ...[NoticeBanner.mock(), const SizedBox(height: 16)],

        // ---- A. Stress ----
        _title('Stress Level Analysis', Icons.speed_rounded),
        AppCard(
          child: Column(
            children: [
              const Pill('Prediction', icon: Icons.auto_awesome_rounded, filled: true),
              const SizedBox(height: 14),
              StressGauge(value: a.stressLevel, min: a.scaleMin, max: a.scaleMax),
              const SizedBox(height: 14),
              Text(a.category,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              if (a.explanation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(a.explanation,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
        if (a.probabilities.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppCard(child: ConfidenceBars(analysis: a)),
        ],
        const SizedBox(height: 10),
        NoticeBanner.disclaimer(),
        const SizedBox(height: 24),

        // ---- B. Cognitive ----
        _title('Cognitive Performance', Icons.psychology_rounded),
        CognitiveSummary(text: a.cognitiveAnalysis),
        CognitiveSection(session: s, analysis: a),
        const SizedBox(height: 12),

        if (a.strengths.isNotEmpty || a.weaknesses.isNotEmpty) ...[
          _title('Strengths & Weaknesses', Icons.balance_rounded),
          StrengthsWeaknesses(analysis: a),
          const SizedBox(height: 12),
        ],

        // ---- C. Recommendations ----
        _title('Personalized Recommendations', Icons.tips_and_updates_rounded),
        RecommendationsSection(items: b.recommendations),
        const SizedBox(height: 12),

        if (a.recommendedGames.isNotEmpty) ...[
          _title('Recommended Games', Icons.sports_esports_rounded),
          RecommendedGames(items: a.recommendedGames),
          const SizedBox(height: 12),
        ],
        if (a.dailyPlan.isNotEmpty) ...[
          _title('Daily Focus Plan', Icons.event_available_rounded),
          DailyPlan(items: a.dailyPlan),
          const SizedBox(height: 16),
        ],

        // ---- D. Chatbot ----
        AppCard(
          color: AppColors.lightLavender,
          shadow: false,
          child: Column(
            children: [
              Text('Have questions about your results?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deep)),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Chat with MindUp AI',
                icon: Icons.chat_bubble_rounded,
                onPressed: () => AppNav.push(context, const ChatbotScreen()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SecondaryButton(
          label: 'Start New Assessment',
          icon: Icons.restart_alt_rounded,
          onPressed: () => AppNav.startNewAssessment(context),
        ),
      ],
    );
  }

  Widget _title(String text, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(text,
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deep)),
          ],
        ),
      );
}
