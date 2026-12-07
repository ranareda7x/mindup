import 'recommendation_model.dart';

class CognitiveIndicator {
  /// attention | working_memory | reaction_time | game_performance
  final String key;
  final String? label;
  final double? score;
  final String? performanceLabel;
  final String? description;

  const CognitiveIndicator({
    required this.key,
    this.label,
    this.score,
    this.performanceLabel,
    this.description,
  });

  factory CognitiveIndicator.fromJson(Map<String, dynamic> j) {
    final key = j['key'];
    if (key is! String) throw const FormatException('Indicator needs key');
    return CognitiveIndicator(
      key: key,
      label: j['label'] as String?,
      score: (j['score'] as num?)?.toDouble(),
      performanceLabel: j['performance_label'] as String?,
      description: j['description'] as String?,
    );
  }
}

class GameSuggestion {
  final String game; // stroop | n_back | pvt | emotion_regulation
  final String reason;
  final String? frequency;
  const GameSuggestion({required this.game, required this.reason, this.frequency});

  factory GameSuggestion.fromJson(Map<String, dynamic> j) {
    final g = j['game'];
    if (g is! String) throw const FormatException('Game suggestion needs game');
    return GameSuggestion(
        game: g,
        reason: (j['reason'] as String?) ?? '',
        frequency: (j['frequency'] as String?)?.isEmpty ?? true
            ? null
            : j['frequency'] as String);
  }

  Map<String, dynamic> toJson() =>
      {'game': game, 'reason': reason, 'frequency': frequency};
}

class PlanItem {
  final String timeBlock;
  final String activity;
  final int? durationMinutes;
  final String? purpose;
  const PlanItem(
      {required this.timeBlock,
      required this.activity,
      this.durationMinutes,
      this.purpose});

  factory PlanItem.fromJson(Map<String, dynamic> j) {
    final t = j['time_block'];
    final a = j['activity'];
    if (t is! String || a is! String) {
      throw const FormatException('Plan item needs time_block and activity');
    }
    final p = j['purpose'] as String?;
    return PlanItem(
        timeBlock: t,
        activity: a,
        durationMinutes: (j['duration_minutes'] as num?)?.toInt(),
        purpose: (p?.isEmpty ?? true) ? null : p);
  }

  Map<String, dynamic> toJson() => {
        'time_block': timeBlock,
        'activity': activity,
        'duration_minutes': durationMinutes,
        'purpose': purpose,
      };
}

List<String> _strings(Object? v) =>
    v is List ? v.whereType<String>().toList() : const [];

class AnalysisResult {
  final double stressLevel;
  final String category;
  final String explanation;
  final double? scaleMin;
  final double? scaleMax;
  final List<CognitiveIndicator> cognitive;
  final bool isMock;
  final double? confidence;
  final Map<String, double> probabilities;
  final Map<String, double> indices;
  final String cognitiveAnalysis;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<GameSuggestion> recommendedGames;
  final List<PlanItem> dailyPlan;

  const AnalysisResult({
    required this.stressLevel,
    required this.category,
    required this.explanation,
    this.scaleMin,
    this.scaleMax,
    this.cognitive = const [],
    this.isMock = false,
    this.confidence,
    this.probabilities = const {},
    this.indices = const {},
    this.cognitiveAnalysis = '',
    this.strengths = const [],
    this.weaknesses = const [],
    this.recommendedGames = const [],
    this.dailyPlan = const [],
  });

  /// Expected keys: stress_level (num), stress_category (string) required;
  /// explanation, scale_min, scale_max, cognitive_indicators optional.
  /// The gauge is only drawn when the backend supplies scale_min/scale_max,
  /// because thresholds belong to the backend.
  factory AnalysisResult.fromJson(Map<String, dynamic> j) {
    final level = j['stress_level'];
    final cat = j['stress_category'];
    if (level is! num || cat is! String) {
      throw const FormatException('Missing stress_level or stress_category');
    }
    final raw = j['cognitive_indicators'];
    return AnalysisResult(
      stressLevel: level.toDouble(),
      category: cat,
      explanation: (j['explanation'] as String?) ?? '',
      scaleMin: (j['scale_min'] as num?)?.toDouble(),
      scaleMax: (j['scale_max'] as num?)?.toDouble(),
      cognitive: raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(CognitiveIndicator.fromJson)
              .toList()
          : const [],
      confidence: (j['confidence'] as num?)?.toDouble(),
      probabilities: {
        if (j['probabilities'] is Map)
          for (final e in (j['probabilities'] as Map).entries)
            if (e.value is num) e.key.toString(): (e.value as num).toDouble(),
      },
      indices: {
  if (j['indices'] is Map)
    for (final e in (j['indices'] as Map).entries)
      if (e.value is num)
        e.key.toString(): (e.value as num).toDouble(),
},
      cognitiveAnalysis: (j['cognitive_analysis'] as String?) ?? '',
      strengths: _strings(j['strengths']),
      weaknesses: _strings(j['weaknesses']),
      recommendedGames: j['recommended_games'] is List
          ? (j['recommended_games'] as List)
              .whereType<Map<String, dynamic>>()
              .map(GameSuggestion.fromJson)
              .toList()
          : const [],
      dailyPlan: j['daily_plan'] is List
          ? (j['daily_plan'] as List)
              .whereType<Map<String, dynamic>>()
              .map(PlanItem.fromJson)
              .toList()
          : const [],
    );
  }

  AnalysisResult copyWith({List<CognitiveIndicator>? cognitive}) =>
      AnalysisResult(
        stressLevel: stressLevel,
        category: category,
        explanation: explanation,
        scaleMin: scaleMin,
        scaleMax: scaleMax,
        cognitive: cognitive ?? this.cognitive,
        isMock: isMock,
        confidence: confidence,
        probabilities: probabilities,
        indices: indices,
        cognitiveAnalysis: cognitiveAnalysis,
        strengths: strengths,
        weaknesses: weaknesses,
        recommendedGames: recommendedGames,
        dailyPlan: dailyPlan,
      );

  Map<String, dynamic> toJson() => {
        'stress_level': stressLevel,
        'stress_category': category,
        'explanation': explanation,
        'confidence': confidence,
        'probabilities': probabilities,
        'indices': indices,
        'cognitive_analysis': cognitiveAnalysis,
        'strengths': strengths,
        'weaknesses': weaknesses,
        'recommended_games': recommendedGames.map((g) => g.toJson()).toList(),
        'daily_plan': dailyPlan.map((p) => p.toJson()).toList(),
        'cognitive_indicators': [
          for (final c in cognitive)
            {
              'key': c.key,
              'score': c.score,
              'performance_label': c.performanceLabel,
              'description': c.description,
            }
        ],
        'is_mock': isMock,
      };
}

class AnalysisBundle {
  final AnalysisResult analysis;
  final List<Recommendation> recommendations;
  final bool isMock;

  const AnalysisBundle({
    required this.analysis,
    required this.recommendations,
    required this.isMock,
  });
}
