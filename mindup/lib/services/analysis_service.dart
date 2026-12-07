import '../core/constants/app_constants.dart';
import '../core/constants/feature_config.dart';
import '../models/analysis_model.dart';
import '../models/assessment_model.dart';
import '../models/game_result_model.dart';
import 'api_service.dart';
import 'local_recommendation_service.dart';
import '../models/recommendation_model.dart';

class IntegrationGapException implements Exception {
  final List<String> missing;

  const IntegrationGapException(this.missing);

  @override
  String toString() =>
      'Required model inputs are missing: ${missing.join(', ')}.';
}

class AnalysisService {
  AnalysisService(this._api);

  final ApiService _api;
  final _recommendationService = LocalRecommendationService();

  static Map<String, dynamic> buildModelFeatures({
    required Assessment assessment,
    StroopResult? stroop,
    NBackResult? nBack,
    PvtResult? pvt,
  }) {
    final n = FeatureConfig.names;
    final features = <String, dynamic>{};
    final missing = <String>[...FeatureConfig.modelFeaturesNotCollected];

    void put(String key, Object? value) {
      if (value == null) {
        missing.add(n[key]!);
      } else {
        features[n[key]!] = value;
      }
    }

    put('age', assessment.age);
    put('gender', assessment.gender);
    put('bmi', assessment.bmi);
    put('sleepHours', assessment.sleepHours);
    put('sleepQuality', assessment.sleepQuality);
    put('daytimeSleepiness', assessment.daytimeSleepiness);
    put('caffeine', assessment.caffeineIntake);
    put('physicalActivity', assessment.physicalActivity);
    put('emotionRegulation', assessment.emotionRegulation);

    put(
      'stroopRt',
      FeatureConfig.stroopRtUnit.fromMs(
        stroop == null
            ? null
            : (FeatureConfig.stroopRtCorrectOnly
                ? stroop.avgCorrectReactionMs
                : stroop.avgReactionMs),
      ),
    );

    put(
      'nBackAccuracy',
      nBack == null
          ? null
          : (FeatureConfig.nBackAccuracyAsPercent
              ? nBack.accuracyPercent
              : nBack.accuracyPercent / 100),
    );

    put('pvtRt', FeatureConfig.pvtRtUnit.fromMs(pvt?.avgReactionMs));

    if (missing.isNotEmpty) {
      throw IntegrationGapException(missing);
    }

    return features;
  }

  Future<AnalysisBundle> analyze({
    required Assessment assessment,
    required StroopResult? stroop,
    required NBackResult? nBack,
    required PvtResult? pvt,
    required EmotionResult? emotion,
  }) async {
    final features = buildModelFeatures(
      assessment: assessment,
      stroop: stroop,
      nBack: nBack,
      pvt: pvt,
    );

    if (AppConfig.useMockBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return _mockBundle();
    }

    if (Endpoints.predict.isEmpty) {
      throw const ApiException(
        'Prediction endpoint is not configured. Set MINDUP_EP_PREDICT=/predict.',
      );
    }

    // Generate Analysis calls /predict ONLY.
    final response = await _api.postJson(
      Endpoints.predict,
      {'features': features},
    );

    if (response is! Map) {
      throw const ApiException(
        'The prediction endpoint returned an unexpected response.',
      );
    }

    final prediction = Map<String, dynamic>.from(response);

    try {
      final stressLevel = (prediction['stress_level'] as num).toDouble();
      final category = prediction['stress_category'] as String;

      final explanation = _recommendationService.buildExplanation(
        category: category,
        stressLevel: stressLevel,
      );

      final cognitiveSummary = _recommendationService.buildCognitiveSummary(
        stroop: stroop,
        nBack: nBack,
        pvt: pvt,
        emotion: emotion,
      );

      final recommendations = _recommendationService.buildRecommendations(
        category: category,
        assessment: assessment,
        stroop: stroop,
        nBack: nBack,
      );

      final analysis = AnalysisResult(
        stressLevel: stressLevel,
        category: category,
        explanation: explanation,
        scaleMin: (prediction['scale_min'] as num?)?.toDouble() ?? 0,
        scaleMax: (prediction['scale_max'] as num?)?.toDouble() ?? 100,
        confidence: (prediction['confidence'] as num?)?.toDouble(),
        probabilities: _readProbabilities(prediction['probabilities']),
        indices: _readIndices(prediction['indices']),
        cognitiveAnalysis: cognitiveSummary,
      );

      return AnalysisBundle(
        analysis: analysis,
        recommendations: recommendations,
        isMock: false,
      );
    } catch (e) {
      throw ApiException(
        'Could not process the prediction response: $e',
      );
    }
  }

  Map<String, double> _readProbabilities(Object? raw) {
    if (raw is! Map) return {};

    return {
      for (final entry in raw.entries)
        if (entry.value is num)
          entry.key.toString(): (entry.value as num).toDouble(),
    };
  }

  Map<String, double> _readIndices(Object? raw) {
    if (raw is! Map) return {};

    return {
      for (final entry in raw.entries)
        if (entry.value is num)
          entry.key.toString(): (entry.value as num).toDouble(),
    };
  }

  AnalysisBundle _mockBundle() {
    return const AnalysisBundle(
      isMock: true,
      analysis: AnalysisResult(
        stressLevel: 5,
        category: 'Placeholder (mock)',
        explanation: 'This is mock data, not a real ML prediction.',
        scaleMin: 0,
        scaleMax: 100,
        isMock: true,
      ),
      recommendations: [
        Recommendation(
          title: 'Improve your sleep routine',
          description: 'Try to maintain a consistent sleep schedule.',
          category: 'Sleep',
          priority: 'Normal',
          icon: 'sleep',
          isMock: true,
        ),
      ],
    );
  }
}

