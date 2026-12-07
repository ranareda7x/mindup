import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/welcome/welcome_screen.dart';
import '../../state/assessment_session.dart';

class AppNav {
  AppNav._();

  static Route<T> _route<T>(Widget page) => PageRouteBuilder<T>(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        transitionsBuilder: (_, anim, __, child) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0.05, 0), end: Offset.zero)
                  .animate(curved),
              child: child,
            ),
          );
        },
      );

  static Future<T?> push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(_route<T>(page));

  /// Confirms, clears the whole session and returns to the Welcome screen.
  static Future<void> startNewAssessment(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Start a new assessment?'),
        content: const Text(
            'Your current answers, game results, analysis and chat will be cleared.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Start new')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<AssessmentSession>().reset();
    Navigator.of(context).pushAndRemoveUntil(
        _route<void>(const WelcomeScreen()), (route) => false);
  }
}
