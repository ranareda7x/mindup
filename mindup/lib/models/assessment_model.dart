import '../core/constants/feature_config.dart';

/// Questionnaire answers. Every field is nullable: nothing is defaulted, so a
/// missing answer can never silently reach the model.
class Assessment {
  int? age;
  Object? gender; // value of a FeatureConfig.genderOptions entry
  double? bmi;
  double? sleepHours;
  double? sleepQuality;
  double? daytimeSleepiness;
  double? caffeineIntake;
  double? physicalActivity; // 0-10, FeatureConfig.physicalActivity
  double? emotionRegulation;

  List<String> get missingLabels {
    final n = FeatureConfig.names;
    return [
      if (age == null) n['age']!,
      if (gender == null) n['gender']!,
      if (bmi == null) n['bmi']!,
      if (sleepHours == null) n['sleepHours']!,
      if (sleepQuality == null) n['sleepQuality']!,
      if (daytimeSleepiness == null) n['daytimeSleepiness']!,
      if (caffeineIntake == null) n['caffeine']!,
      if (physicalActivity == null) n['physicalActivity']!,
      if (emotionRegulation == null) n['emotionRegulation']!,
    ];
  }

  bool get isComplete => missingLabels.isEmpty;

  void clear() {
    age = null;
    gender = null;
    bmi = null;
    sleepHours = null;
    sleepQuality = null;
    daytimeSleepiness = null;
    caffeineIntake = null;
    physicalActivity = null;
    emotionRegulation = null;
  }

  Map<String, dynamic> toJson() {
    final n = FeatureConfig.names;
    return {
      n['age']!: age,
      n['gender']!: gender,
      n['bmi']!: bmi,
      n['sleepHours']!: sleepHours,
      n['sleepQuality']!: sleepQuality,
      n['daytimeSleepiness']!: daytimeSleepiness,
      n['caffeine']!: caffeineIntake,
      n['physicalActivity']!: physicalActivity,
      n['emotionRegulation']!: emotionRegulation,
    };
  }
}
