import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/feature_config.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../models/assessment_model.dart';
import '../../state/assessment_session.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../games/games_screen.dart';
import 'widgets/choice_cards_field.dart';
import 'widgets/question_card.dart';
import 'widgets/scale_slider_field.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  static const _titles = [
    'Personal information',
    'Sleep',
    'Lifestyle',
    'Emotional wellbeing',
    'Review your answers',
  ];

  int _step = 0;
  bool _attempted = false;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ageCtrl;
  late final TextEditingController _bmiCtrl;

  @override
  void initState() {
    super.initState();
    final a = context.read<AssessmentSession>().assessment;
    _ageCtrl = TextEditingController(text: a.age?.toString() ?? '');
    _bmiCtrl = TextEditingController(text: a.bmi?.toString() ?? '');
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _bmiCtrl.dispose();
    super.dispose();
  }

  bool _stepValid(Assessment a) {
    switch (_step) {
      case 0:
        final formOk = _formKey.currentState?.validate() ?? false;
        return formOk && a.gender != null;
      case 1:
        return a.sleepHours != null &&
            a.sleepQuality != null &&
            a.daytimeSleepiness != null;
      case 2:
        return a.caffeineIntake != null && a.physicalActivity != null;
      case 3:
        return a.emotionRegulation != null;
      default:
        return a.isComplete;
    }
  }

  void _next(AssessmentSession s) {
    if (!_stepValid(s.assessment)) {
      setState(() => _attempted = true);
      return;
    }
    if (_step < 4) {
      setState(() {
        _step++;
        _attempted = false;
      });
    } else {
      AppNav.push(context, const GamesScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AssessmentSession>();
    final a = session.assessment;
    final progress = (_step + 1) / _titles.length;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Assessment')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              children: [
                _ProgressHeader(
                    step: _step, total: _titles.length, title: _titles[_step], value: progress),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: KeyedSubtree(
                        key: ValueKey(_step),
                        child: _buildStep(session, a),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Back',
                        icon: Icons.arrow_back_rounded,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        label: _step == 4 ? 'Continue to Cognitive Games' : 'Next',
                        onPressed: () => _next(session),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(AssessmentSession s, Assessment a) {
    switch (_step) {
      case 0:
        return _personal(s, a);
      case 1:
        return _sleep(s, a);
      case 2:
        return _lifestyle(s, a);
      case 3:
        return _emotional(s, a);
      default:
        return _review(a);
    }
  }

  // ---------------- Step 0 ----------------
  Widget _personal(AssessmentSession s, Assessment a) {
    const ageSpec = FeatureConfig.age;
    const bmiSpec = FeatureConfig.bmi;
    return Form(
      key: _formKey,
      autovalidateMode: _attempted
          ? AutovalidateMode.always
          : AutovalidateMode.onUserInteraction,
      child: Column(
        children: [
          QuestionCard(
            title: 'How old are you?',
            child: TextFormField(
              controller: _ageCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(hintText: 'Age in years'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null) return 'Please enter your age';
                if (n < ageSpec.min || n > ageSpec.max) {
                  return 'Enter an age between ${ageSpec.min.toInt()} and ${ageSpec.max.toInt()}';
                }
                return null;
              },
              onChanged: (v) {
                final n = int.tryParse(v);
                final ok = n != null && n >= ageSpec.min && n <= ageSpec.max;
                s.updateAssessment((x) => x.age = ok ? n : null);
              },
            ),
          ),
          ChoiceCardsField(
            title: 'Gender',
            options: FeatureConfig.genderOptions,
            selected: a.gender,
            showError: _attempted,
            onSelected: (v) => s.updateAssessment((x) => x.gender = v),
          ),
          QuestionCard(
            title: 'What is your BMI?',
            help:
                'Body Mass Index = weight (kg) ÷ height (m)². If you are not sure, '
                'calculate it first with a BMI calculator.',
            child: TextFormField(
              controller: _bmiCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(hintText: 'e.g. 22.5'),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null) return 'Please enter your BMI';
                if (n < bmiSpec.min || n > bmiSpec.max) {
                  return 'Enter a BMI between ${bmiSpec.min.toInt()} and ${bmiSpec.max.toInt()}';
                }
                return null;
              },
              onChanged: (v) {
                final n = double.tryParse(v);
                final ok = n != null && n >= bmiSpec.min && n <= bmiSpec.max;
                s.updateAssessment((x) => x.bmi = ok ? n : null);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Step 1 ----------------
  Widget _sleep(AssessmentSession s, Assessment a) => Column(
        children: [
          ScaleSliderField(
            title: 'How many hours do you usually sleep per night?',
            spec: FeatureConfig.sleepHours,
            value: a.sleepHours,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.sleepHours = v),
          ),
          ScaleSliderField(
            title: 'How would you rate your sleep quality?',
            help: 'Think about how rested you feel when you wake up.',
            spec: FeatureConfig.sleepQuality,
            value: a.sleepQuality,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.sleepQuality = v),
          ),
          ScaleSliderField(
            title: 'How sleepy do you feel during the day?',
            help: 'How often you feel drowsy or struggle to stay awake.',
            spec: FeatureConfig.daytimeSleepiness,
            value: a.daytimeSleepiness,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.daytimeSleepiness = v),
          ),
        ],
      );

  // ---------------- Step 2 ----------------
  Widget _lifestyle(AssessmentSession s, Assessment a) => Column(
        children: [
          ScaleSliderField(
            title: 'How much caffeine do you consume?',
            help: 'Coffee, tea, energy drinks and similar.',
            spec: FeatureConfig.caffeine,
            value: a.caffeineIntake,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.caffeineIntake = v),
          ),
          ScaleSliderField(
            title: 'How physically active are you?',
            help: '0 = no exercise, 10 = intense exercise most days.',
            spec: FeatureConfig.physicalActivity,
            value: a.physicalActivity,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.physicalActivity = v),
          ),
        ],
      );

  // ---------------- Step 3 ----------------
  Widget _emotional(AssessmentSession s, Assessment a) => Column(
        children: [
          ScaleSliderField(
            title: 'How well can you manage your emotions when stressed?',
            help:
                'This question looks at how easily you can calm yourself, keep '
                'perspective and respond thoughtfully when you feel upset or '
                'under pressure. There is no right or wrong answer.',
            spec: FeatureConfig.emotionRegulation,
            value: a.emotionRegulation,
            showError: _attempted,
            onChanged: (v) => s.updateAssessment((x) => x.emotionRegulation = v),
          ),
        ],
      );

  // ---------------- Step 4: review ----------------
  Widget _review(Assessment a) {
    String f(ScaleSpec spec, double? v) => v == null ? '—' : spec.format(v);
    return Column(
      children: [
        _ReviewGroup(title: 'Personal', onEdit: () => _goTo(0), rows: [
          MapEntry('Age', a.age == null ? '—' : '${a.age} years'),
          MapEntry('Gender',
              FeatureConfig.labelFor(FeatureConfig.genderOptions, a.gender)),
          MapEntry('BMI', a.bmi?.toString() ?? '—'),
        ]),
        _ReviewGroup(title: 'Sleep', onEdit: () => _goTo(1), rows: [
          MapEntry('Sleep hours', f(FeatureConfig.sleepHours, a.sleepHours)),
          MapEntry('Sleep quality', f(FeatureConfig.sleepQuality, a.sleepQuality)),
          MapEntry('Daytime sleepiness',
              f(FeatureConfig.daytimeSleepiness, a.daytimeSleepiness)),
        ]),
        _ReviewGroup(title: 'Lifestyle', onEdit: () => _goTo(2), rows: [
          MapEntry('Caffeine', f(FeatureConfig.caffeine, a.caffeineIntake)),
          MapEntry('Physical activity',
              f(FeatureConfig.physicalActivity, a.physicalActivity)),
        ]),
        _ReviewGroup(title: 'Emotional', onEdit: () => _goTo(3), rows: [
          MapEntry('Emotion regulation',
              f(FeatureConfig.emotionRegulation, a.emotionRegulation)),
        ]),
      ],
    );
  }

  void _goTo(int step) => setState(() {
        _step = step;
        _attempted = false;
      });
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader(
      {required this.step,
      required this.total,
      required this.title,
      required this.value});
  final int step;
  final int total;
  final String title;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deep)),
            ),
            Text('${step + 1} / $total',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 300),
            builder: (_, v, __) => LinearProgressIndicator(
              value: v,
              minHeight: 8,
              backgroundColor: AppColors.lightLavender,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewGroup extends StatelessWidget {
  const _ReviewGroup(
      {required this.title, required this.rows, required this.onEdit});
  final String title;
  final List<MapEntry<String, String>> rows;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deep)),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
              ],
            ),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(r.key,
                            style: GoogleFonts.poppins(
                                fontSize: 13.5, color: AppColors.textSecondary))),
                    Text(r.value,
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
