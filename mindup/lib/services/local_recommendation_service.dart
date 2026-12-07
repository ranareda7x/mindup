import '../models/assessment_model.dart';
import '../models/game_result_model.dart';
import '../models/recommendation_model.dart';

class LocalRecommendationService {
  String buildExplanation({
    required String category,
    required double stressLevel,
  }) {
    switch (category.toLowerCase()) {
      case 'low':
        return 'The ML model classified your assessment as Low stress. '
            'Keep maintaining healthy daily habits and a balanced routine.';

      case 'medium':
        return 'The ML model classified your assessment as Medium stress. '
            'Pay attention to your daily routine, sleep, and relaxation time.';

      case 'high':
        return 'The ML model classified your assessment as High stress. '
            'Consider taking regular breaks and focusing on healthy coping '
            'habits. If stress is affecting your daily life, consider speaking '
            'with a qualified professional.';

      default:
        return 'Your predicted stress index is '
            '${stressLevel.toStringAsFixed(1)} out of 100. '
            'This is an experimental model result, not a diagnosis.';
    }
  }

  String buildCognitiveSummary({
    required StroopResult? stroop,
    required NBackResult? nBack,
    required PvtResult? pvt,
    required EmotionResult? emotion,
  }) {
    final parts = <String>[];

    if (stroop != null) {
      parts.add(
        'Stroop Test: ${stroop.accuracyPercent.toStringAsFixed(1)}% accuracy.',
      );
    }

    if (nBack != null) {
      parts.add(
        'N-Back: ${nBack.accuracyPercent.toStringAsFixed(1)}% accuracy '
        'at ${nBack.level}-back level.',
      );
    }

    if (pvt != null) {
      parts.add(
        'Reaction Time: average ${pvt.avgReactionMs.toStringAsFixed(0)} ms.',
      );
    }

    if (emotion != null) {
      parts.add(
        'Emotion Regulation activity completed: '
        '${emotion.score}/${emotion.maxScore}.',
      );
    }

    if (parts.isEmpty) {
      return 'No cognitive game results are available.';
    }

    return 'Here is a summary of your recorded game results:\n\n'
        '${parts.join('\n')}';
  }

  List<Recommendation> buildRecommendations({
    required String category,
    required Assessment assessment,
    required StroopResult? stroop,
    required NBackResult? nBack,
  }) {
    final recommendations = <Recommendation>[];

    final normalizedCategory = category.toLowerCase();

    if (normalizedCategory == 'high') {
      recommendations.add(
        const Recommendation(
          title: 'Make time for relaxation',
          description:
              'Include short relaxation breaks in your day. '
              'Try slow breathing or a quiet activity.',
          category: 'Stress Management',
          priority: 'High',
          icon: 'relax',
          action: 'Try a 5-minute relaxation break.',
        ),
      );
    } else if (normalizedCategory == 'medium') {
      recommendations.add(
        const Recommendation(
          title: 'Balance your daily routine',
          description:
              'Organize your tasks and include short breaks '
              'between activities.',
          category: 'Stress Management',
          priority: 'Medium',
          icon: 'stress',
          action: 'Plan short breaks throughout your day.',
        ),
      );
    } else {
      recommendations.add(
        const Recommendation(
          title: 'Maintain your healthy habits',
          description:
              'Continue following a balanced routine and make time '
              'for activities that help you feel comfortable.',
          category: 'Wellbeing',
          priority: 'Normal',
          icon: 'focus',
        ),
      );
    }

    final sleepHours = assessment.sleepHours;
    if (sleepHours != null && sleepHours < 7) {
      recommendations.add(
        const Recommendation(
          title: 'Improve your sleep duration',
          description:
              'Your reported sleep duration is below 7 hours. '
              'Try to create a regular sleep schedule and allow enough '
              'time for rest.',
          category: 'Sleep',
          priority: 'High',
          icon: 'sleep',
          action: 'Try going to bed at a consistent time.',
        ),
      );
    }

    final caffeine = assessment.caffeineIntake;
    if (caffeine != null && caffeine >= 3) {
      recommendations.add(
        const Recommendation(
          title: 'Be mindful of caffeine intake',
          description:
              'You reported drinking 3 or more cups of caffeine daily. '
              'Notice whether caffeine affects your sleep or feelings '
              'of restlessness.',
          category: 'Lifestyle',
          priority: 'Normal',
          icon: 'focus',
          action: 'Consider reducing late-day caffeine gradually.',
        ),
      );
    }

    final activity = assessment.physicalActivity;
    if (activity != null && activity <= 2) {
      recommendations.add(
        const Recommendation(
          title: 'Add light physical activity',
          description:
              'Consider adding comfortable movement to your routine, '
              'such as walking or gentle stretching.',
          category: 'Physical Activity',
          priority: 'Normal',
          icon: 'activity',
          action: 'Start with a short walk if suitable for you.',
        ),
      );
    }

    if (stroop != null && stroop.accuracyPercent < 70) {
      recommendations.add(
        const Recommendation(
          title: 'Practice attention activities',
          description:
              'You may benefit from practicing attention-focused '
              'activities regularly. Treat this as a practice suggestion, '
              'not a clinical assessment.',
          category: 'Cognitive Training',
          priority: 'Normal',
          icon: 'focus',
          action: 'Try the Stroop game again during a future session.',
        ),
      );
    }

    if (nBack != null && nBack.accuracyPercent < 70) {
      recommendations.add(
        const Recommendation(
          title: 'Practice working memory',
          description:
              'Short and regular memory exercises may help you practice '
              'working-memory tasks.',
          category: 'Cognitive Training',
          priority: 'Normal',
          icon: 'memory',
          action: 'Try the N-Back game again during a future session.',
        ),
      );
    }

    return recommendations;
  }
}