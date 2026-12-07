double _mean(List<int> v) =>
    v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;

class StroopResult {
  final int totalQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final double accuracyPercent;
  final double avgReactionMs; // all responses
  final double? avgCorrectReactionMs; // correct responses only
  final List<int> reactionTimesMs;
  final DateTime completedAt;

  const StroopResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.accuracyPercent,
    required this.avgReactionMs,
    required this.avgCorrectReactionMs,
    required this.reactionTimesMs,
    required this.completedAt,
  });

  factory StroopResult.fromTrials({
    required List<int> reactionTimesMs,
    required List<bool> correct,
  }) {
    final total = reactionTimesMs.length;
    final ok = correct.where((c) => c).length;
    final correctRts = <int>[
      for (var i = 0; i < total; i++)
        if (correct[i]) reactionTimesMs[i],
    ];
    return StroopResult(
      totalQuestions: total,
      correctAnswers: ok,
      incorrectAnswers: total - ok,
      accuracyPercent: total == 0 ? 0 : ok / total * 100,
      avgReactionMs: _mean(reactionTimesMs),
      avgCorrectReactionMs: correctRts.isEmpty ? null : _mean(correctRts),
      reactionTimesMs: List.unmodifiable(reactionTimesMs),
      completedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'total_questions': totalQuestions,
        'correct_answers': correctAnswers,
        'incorrect_answers': incorrectAnswers,
        'accuracy_percent': accuracyPercent,
        'avg_reaction_ms': avgReactionMs,
        'avg_correct_reaction_ms': avgCorrectReactionMs,
        'reaction_times_ms': reactionTimesMs,
      };
}

class NBackResult {
  final int totalTrials; // scored trials
  final int correctAnswers;
  final int noResponse;
  final double accuracyPercent;
  final int level;
  final int completionTimeMs;
  final DateTime completedAt;

  const NBackResult({
    required this.totalTrials,
    required this.correctAnswers,
    required this.noResponse,
    required this.accuracyPercent,
    required this.level,
    required this.completionTimeMs,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'total_trials': totalTrials,
        'correct_answers': correctAnswers,
        'no_response': noResponse,
        'accuracy_percent': accuracyPercent,
        'n_back_level': level,
        'completion_time_ms': completionTimeMs,
      };
}

class PvtResult {
  final List<int> reactionTimesMs;
  final double avgReactionMs;
  final int fastestMs;
  final int slowestMs;
  final int errors; // premature taps
  final int missed; // no tap within the response window
  final DateTime completedAt;

  const PvtResult({
    required this.reactionTimesMs,
    required this.avgReactionMs,
    required this.fastestMs,
    required this.slowestMs,
    required this.errors,
    required this.missed,
    required this.completedAt,
  });

  /// Requires at least one valid reaction time.
  factory PvtResult.fromTrials({
    required List<int> reactionTimesMs,
    required int errors,
    required int missed,
  }) {
    assert(reactionTimesMs.isNotEmpty);
    return PvtResult(
      reactionTimesMs: List.unmodifiable(reactionTimesMs),
      avgReactionMs: _mean(reactionTimesMs),
      fastestMs: reactionTimesMs.reduce((a, b) => a < b ? a : b),
      slowestMs: reactionTimesMs.reduce((a, b) => a > b ? a : b),
      errors: errors,
      missed: missed,
      completedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'reaction_times_ms': reactionTimesMs,
        'avg_reaction_ms': avgReactionMs,
        'fastest_ms': fastestMs,
        'slowest_ms': slowestMs,
        'errors': errors,
        'missed': missed,
      };
}

class EmotionAnswer {
  final String scenarioId;
  final int optionIndex;
  final String optionText;
  final int points;

  const EmotionAnswer({
    required this.scenarioId,
    required this.optionIndex,
    required this.optionText,
    required this.points,
  });

  Map<String, dynamic> toJson() => {
        'scenario_id': scenarioId,
        'option_index': optionIndex,
        'option_text': optionText,
        'points': points,
      };
}

/// Score of the in-app coping-strategies activity (predefined scoring rules).
/// NOT a clinically validated measure and NOT the Emotion_Regulation_Score
/// dataset feature, which comes from the questionnaire.
class EmotionResult {
  final List<EmotionAnswer> answers;
  final int totalQuestions;
  final int score;
  final int maxScore;
  final DateTime completedAt;

  const EmotionResult({
    required this.answers,
    required this.totalQuestions,
    required this.score,
    required this.maxScore,
    required this.completedAt,
  });

  double get scorePercent => maxScore == 0 ? 0 : score / maxScore * 100;

  Map<String, dynamic> toJson() => {
        'selected_responses': answers.map((a) => a.toJson()).toList(),
        'total_questions': totalQuestions,
        'score': score,
        'max_score': maxScore,
        'completed': true,
      };
}
