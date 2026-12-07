import 'package:flutter_test/flutter_test.dart';
import 'package:mindup/models/analysis_model.dart';
import 'package:mindup/models/assessment_model.dart';
import 'package:mindup/models/game_result_model.dart';
import 'package:mindup/services/analysis_service.dart';

void main() {
  test('StroopResult computes accuracy and averages', () {
    final r = StroopResult.fromTrials(
        reactionTimesMs: [500, 700, 600, 800], correct: [true, false, true, true]);
    expect(r.totalQuestions, 4);
    expect(r.correctAnswers, 3);
    expect(r.accuracyPercent, 75);
    expect(r.avgReactionMs, 650);
    expect(r.avgCorrectReactionMs, closeTo(633.33, 0.01));
  });

  test('PvtResult computes fastest/slowest/average', () {
    final r = PvtResult.fromTrials(
        reactionTimesMs: [300, 250, 400], errors: 1, missed: 0);
    expect(r.fastestMs, 250);
    expect(r.slowestMs, 400);
    expect(r.avgReactionMs, closeTo(316.67, 0.01));
  });

  test('Feature builder reports gaps instead of inventing values', () {
    expect(
      () => AnalysisService.buildModelFeatures(assessment: Assessment()),
      throwsA(isA<IntegrationGapException>()),
    );
  });

  test('AnalysisResult parses prediction + LLM insights', () {
    final r = AnalysisResult.fromJson({
      'stress_level': 62.5,
      'stress_category': 'Medium',
      'confidence': 0.7,
      'probabilities': {'Low': 0.1, 'Medium': 0.7, 'High': 0.2},
      'explanation': 'x',
      'strengths': ['a'],
      'recommended_games': [
        {'game': 'stroop', 'reason': 'r', 'frequency': ''}
      ],
      'daily_plan': [
        {'time_block': 'Morning', 'activity': 'walk', 'duration_minutes': 10}
      ],
    });
    expect(r.probabilities['Medium'], 0.7);
    expect(r.recommendedGames.single.frequency, isNull);
    expect(r.dailyPlan.single.durationMinutes, 10);
  });
}
