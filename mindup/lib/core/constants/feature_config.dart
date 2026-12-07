import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// DATASET ALIGNMENT – the single place to edit.
///
/// Every scale range, unit, option value and transformation below must match
/// the data the Advanced ML model was trained on. The defaults are UI
/// placeholders, NOT confirmed dataset definitions (marked TODO(dataset)).
/// The app never converts between scales on its own: only the explicit
/// switches below are applied.
/// ---------------------------------------------------------------------------

class ScaleSpec {
  final double min;
  final double max;
  final double step;
  final String unit;
  final String minLabel;
  final String maxLabel;

  const ScaleSpec({
    required this.min,
    required this.max,
    this.step = 1,
    this.unit = '',
    this.minLabel = '',
    this.maxLabel = '',
  });

  int get divisions => ((max - min) / step).round();

  String format(double v) {
    final n = step % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return unit.isEmpty ? n : '$n $unit';
  }
}

class ChoiceOption {
  final String label;
  final Object value; // exactly what is sent to the model
  final String? description;
  final IconData icon;

  const ChoiceOption({
    required this.label,
    required this.value,
    required this.icon,
    this.description,
  });
}

enum TimeUnit { milliseconds, seconds }

extension TimeUnitX on TimeUnit {
  double? fromMs(double? ms) {
    if (ms == null) return null;
    return this == TimeUnit.seconds ? ms / 1000 : ms;
  }

  String get label => this == TimeUnit.seconds ? 's' : 'ms';
}

class FeatureConfig {
  FeatureConfig._();

  /// Internal key -> dataset column name sent to the backend.
  static const Map<String, String> names = {
    'age': 'Age',
    'gender': 'Gender',
    'bmi': 'BMI',
    'sleepHours': 'Sleep_Hours',
    'sleepQuality': 'Sleep_Quality_Score',
    'daytimeSleepiness': 'Daytime_Sleepiness',
    'caffeine': 'Caffeine_Intake',
    'physicalActivity': 'Physical_Activity_Level',
    'emotionRegulation': 'Emotion_Regulation_Score',
    'stroopRt': 'Stroop_Task_Reaction_Time',
    'nBackAccuracy': 'N_Back_Accuracy',
    'pvtRt': 'PVT_Reaction_Time',
  };

  /// Add the dataset names of any model feature the UI does NOT collect yet.
  /// While this list is non-empty the analysis refuses to run and reports the
  /// integration gap instead of sending incomplete data.
  static const List<String> modelFeaturesNotCollected = [];

  // ----- Game-derived feature transformations (explicit, configurable) -----
  // TODO(dataset): confirm units used in the training data.
  static const TimeUnit stroopRtUnit = TimeUnit.seconds; // dataset: 1.6-4.5 s
  static const TimeUnit pvtRtUnit = TimeUnit.milliseconds;

  /// true -> N_Back_Accuracy sent as 0–100, false -> 0–1.
  static const bool nBackAccuracyAsPercent = true;

  /// true -> Stroop RT averaged over correct answers only, false -> all answers.
  static const bool stroopRtCorrectOnly = false;

  // ----- Questionnaire scales: TODO(dataset) confirm every range & unit -----
  static const ScaleSpec age =
      ScaleSpec(min: 10, max: 100, unit: 'years'); // validation bounds only
  static const ScaleSpec bmi =
      ScaleSpec(min: 10, max: 60, step: 0.1); // validation bounds only
  // Ranges follow the training dataset (see backend/train_model.py).
  static const ScaleSpec sleepHours = ScaleSpec(
      min: 2, max: 12, step: 0.5, unit: 'hours', minLabel: '2 h', maxLabel: '12 h');
  static const ScaleSpec sleepQuality = ScaleSpec(
      min: 0, max: 20, minLabel: 'Very poor', maxLabel: 'Excellent');
  static const ScaleSpec daytimeSleepiness = ScaleSpec(
      min: 0, max: 24, minLabel: 'Fully alert', maxLabel: 'Extremely sleepy');
  static const ScaleSpec caffeine = ScaleSpec(
      min: 0, max: 5, unit: 'cups/day', minLabel: 'None', maxLabel: '5+ cups');
  static const ScaleSpec physicalActivity = ScaleSpec(
      min: 0, max: 10, minLabel: 'Inactive', maxLabel: 'Very active');
  static const ScaleSpec emotionRegulation = ScaleSpec(
      min: 10, max: 67, minLabel: 'Very difficult', maxLabel: 'Very easy');

  static const List<ChoiceOption> genderOptions = [
    ChoiceOption(label: 'Male', value: 'Male', icon: Icons.male_rounded),
    ChoiceOption(label: 'Female', value: 'Female', icon: Icons.female_rounded),
  ];

  static String labelFor(List<ChoiceOption> options, Object? value) {
    for (final o in options) {
      if (o.value == value) return o.label;
    }
    return '—';
  }
}
