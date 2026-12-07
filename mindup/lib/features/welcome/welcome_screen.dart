import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/navigation/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/brain_illustration.dart';
import '../../shared/widgets/mindup_logo.dart';
import '../assessment/assessment_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.softGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                          offset: Offset(0, 20 * (1 - t)), child: child),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        const MindUpLogo(size: 52),
                        const Spacer(),
                        const BrainIllustration(size: 250),
                        const SizedBox(height: 20),
                        Text('Cognitive Training & Stress Assessment',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deep,
                                height: 1.3)),
                        const SizedBox(height: 12),
                        Text(
                          'Understand your mind, assess your stress, and improve your daily focus.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              height: 1.55,
                              color: AppColors.textSecondary),
                        ),
                        const Spacer(),
                        PrimaryButton(
                          label: 'Start Assessment',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () =>
                              AppNav.push(context, const AssessmentScreen()),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'An experimental wellness tool – not a medical diagnosis.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
