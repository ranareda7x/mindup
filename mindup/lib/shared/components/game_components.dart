import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/notice_banner.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: child,
        ),
      ),
    );
  }
}

class GameIntroView extends StatelessWidget {
  const GameIntroView({
    super.key,
    required this.icon,
    required this.title,
    required this.purpose,
    required this.instructions,
    required this.duration,
    required this.onStart,
    this.extra,
  });

  final IconData icon;
  final String title;
  final String purpose;
  final List<String> instructions;
  final String duration;
  final VoidCallback onStart;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Icon(icon, color: Colors.white, size: 44),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deep)),
              ),
              const SizedBox(height: 6),
              Center(child: Pill('About $duration', icon: Icons.timer_outlined)),
              const SizedBox(height: 18),
              AppCard(
                color: AppColors.lightLavender,
                shadow: false,
                child: Text(purpose,
                    style: GoogleFonts.poppins(
                        fontSize: 14, height: 1.5, color: AppColors.deep)),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('How it works',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deep)),
                    const SizedBox(height: 10),
                    for (var i = 0; i < instructions.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle),
                              child: Text('${i + 1}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(instructions[i],
                                    style: GoogleFonts.poppins(
                                        fontSize: 14, height: 1.45))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (extra != null) ...[const SizedBox(height: 16), extra!],
            ],
          ),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
            label: 'Start', icon: Icons.play_arrow_rounded, onPressed: onStart),
      ],
    );
  }
}

class GameResultView extends StatelessWidget {
  const GameResultView({
    super.key,
    required this.stats,
    required this.onRestart,
    required this.onBack,
    this.success = true,
    this.note,
    this.heading,
  });

  final List<MapEntry<String, String>> stats;
  final VoidCallback onRestart;
  final VoidCallback onBack;
  final bool success;
  final String? note;
  final String? heading;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: success ? AppColors.primary : AppColors.lightLavender,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Icon(
                      success ? Icons.check_rounded : Icons.refresh_rounded,
                      size: 48,
                      color: success ? Colors.white : AppColors.deep),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(heading ?? (success ? 'Game complete!' : 'Try again'),
                    style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deep)),
              ),
              const SizedBox(height: 18),
              if (stats.isNotEmpty)
                AppCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 18, color: AppColors.lightLavender),
                        Row(
                          children: [
                            Expanded(
                                child: Text(stats[i].key,
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: AppColors.textSecondary))),
                            Text(stats[i].value,
                                style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deep)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              if (note != null) ...[
                const SizedBox(height: 14),
                NoticeBanner(text: note!),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: SecondaryButton(
                    label: 'Restart',
                    icon: Icons.replay_rounded,
                    onPressed: onRestart)),
            const SizedBox(width: 12),
            Expanded(
                child: PrimaryButton(
                    label: 'Back to games', onPressed: onBack)),
          ],
        ),
      ],
    );
  }
}

/// Small progress header used inside games.
class GameProgressHeader extends StatelessWidget {
  const GameProgressHeader(
      {super.key, required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            minHeight: 8,
            backgroundColor: AppColors.lightLavender,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
