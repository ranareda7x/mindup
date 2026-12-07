import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/game_result_model.dart';
import '../../../shared/components/game_components.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../state/assessment_session.dart';

enum _Stage { intro, playing, result }

class _Option {
  final String text;
  final int points; // predefined rule: 2 = helpful, 1 = partly helpful, 0 = less helpful
  final String feedback;
  const _Option(this.text, this.points, this.feedback);
}

class _Scenario {
  final String id;
  final String situation;
  final List<_Option> options;
  const _Scenario(this.id, this.situation, this.options);
}

const _scenarios = <_Scenario>[
  _Scenario('deadline',
      'You have an important deadline tomorrow and feel overwhelmed by everything left to do.', [
    _Option('Write a short list, pick the most important task and start with it.', 2,
        'Breaking pressure into small, ordered steps makes it feel more manageable.'),
    _Option('Scroll social media for a while first to clear your head.', 1,
        'A short break can help, but long avoidance often adds to the stress.'),
    _Option('Tell yourself you can\'t handle it and give up for tonight.', 0,
        'Giving up usually increases stress later. Starting with one small step is more helpful.'),
  ]),
  _Scenario('cancelled',
      'A friend cancels plans at the last minute and you feel upset.', [
    _Option('Say nothing and pretend it doesn\'t matter.', 1,
        'Hiding your feelings can make them linger. Naming them is usually healthier.'),
    _Option('Pause, notice how you feel, then calmly tell them it was disappointing.', 2,
        'Acknowledging the feeling and communicating calmly is a healthy way to respond.'),
    _Option('Send an angry message straight away.', 0,
        'Acting in the heat of the moment can hurt the relationship. A short pause helps.'),
  ]),
  _Scenario('feedback',
      'You receive critical feedback on your work or studies.', [
    _Option('Decide you are bad at this and think about quitting.', 0,
        'All-or-nothing thinking makes feedback feel bigger than it is.'),
    _Option('Accept it quietly but keep replaying it all day.', 1,
        'Accepting feedback is good, but dwelling on it drains energy.'),
    _Option('Take a moment, look for what is useful and ask questions if unclear.', 2,
        'Looking for what you can learn turns criticism into progress.'),
  ]),
  _Scenario('sleep',
      'You can\'t fall asleep because your mind keeps racing.', [
    _Option('Do slow breathing or a calm activity in dim light until sleepy.', 2,
        'Calming routines help your body wind down.'),
    _Option('Scroll on your phone in bed until you fall asleep.', 1,
        'Screens can keep your mind active and delay sleep.'),
    _Option('Stay in bed getting more frustrated and checking the clock.', 0,
        'Clock-watching and frustration usually make it harder to fall asleep.'),
  ]),
  _Scenario('mistake',
      'You make a mistake in front of other people and feel embarrassed.', [
    _Option('Replay it again and again and blame yourself harshly.', 0,
        'Harsh self-criticism keeps embarrassment alive.'),
    _Option('Laugh it off but stay silent for the rest of the meeting.', 1,
        'Humour helps, but withdrawing can keep the discomfort going.'),
    _Option('Acknowledge it, fix it if needed and remind yourself everyone makes mistakes.', 2,
        'Self-compassion helps you recover quickly.'),
  ]),
  _Scenario('presentation',
      'Your heart is racing and your thoughts are speeding up before a big presentation.', [
    _Option('Ignore the feeling and hope it passes.', 1,
        'Ignoring tension rarely removes it. Doing something small about it works better.'),
    _Option('Cancel or avoid the presentation if you can.', 0,
        'Avoidance brings short-term relief but strengthens the worry over time.'),
    _Option('Slow your breathing, relax your shoulders and focus on your first sentence.', 2,
        'Slow breathing and a small focus point help calm the body and mind.'),
  ]),
];

class EmotionRegulationScreen extends StatefulWidget {
  const EmotionRegulationScreen({super.key});

  @override
  State<EmotionRegulationScreen> createState() => _EmotionRegulationScreenState();
}

class _EmotionRegulationScreenState extends State<EmotionRegulationScreen> {
  final _rand = Random();
  _Stage _stage = _Stage.intro;
  int _q = 0;
  List<int> _order = [];
  int? _selected; // index into the scenario's original options
  final List<EmotionAnswer> _answers = [];
  EmotionResult? _result;

  int get _maxScore => _scenarios.fold<int>(
      0, (sum, s) => sum + s.options.map((o) => o.points).reduce(max));

  void _start() {
    _q = 0;
    _answers.clear();
    _selected = null;
    _result = null;
    _shuffle();
    setState(() => _stage = _Stage.playing);
  }

  void _shuffle() {
    _order = List.generate(_scenarios[_q].options.length, (i) => i)
      ..shuffle(_rand);
  }

  void _select(int optionIndex) {
    if (_selected != null) return;
    final sc = _scenarios[_q];
    final o = sc.options[optionIndex];
    _answers.add(EmotionAnswer(
        scenarioId: sc.id,
        optionIndex: optionIndex,
        optionText: o.text,
        points: o.points));
    setState(() => _selected = optionIndex);
  }

  void _next() {
    if (_q < _scenarios.length - 1) {
      setState(() {
        _q++;
        _selected = null;
        _shuffle();
      });
    } else {
      final r = EmotionResult(
        answers: List.unmodifiable(_answers),
        totalQuestions: _scenarios.length,
        score: _answers.fold<int>(0, (s, a) => s + a.points),
        maxScore: _maxScore,
        completedAt: DateTime.now(),
      );
      context.read<AssessmentSession>().setEmotion(r);
      setState(() {
        _result = r;
        _stage = _Stage.result;
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      GamePage(title: 'Emotion Regulation', child: _body());

  Widget _body() {
    switch (_stage) {
      case _Stage.intro:
        return GameIntroView(
          icon: Icons.favorite_rounded,
          title: 'Emotion Regulation Activity',
          purpose:
              'An interactive activity about emotional awareness and coping '
              'strategies. It is a learning exercise, not a clinically validated '
              'test or a diagnosis.',
          duration: '2 minutes',
          instructions: [
            'You will see ${_scenarios.length} everyday situations.',
            'Choose the response you think would help most.',
            'You get short feedback after each answer. Points follow predefined rules.',
          ],
          onStart: _start,
        );
      case _Stage.playing:
        final sc = _scenarios[_q];
        final answered = _selected != null;
        return Column(
          children: [
            GameProgressHeader(
                label: 'Situation ${_q + 1} of ${_scenarios.length}',
                value: (_q + (answered ? 1 : 0)) / _scenarios.length),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  AppCard(
                    color: AppColors.lightLavender,
                    shadow: false,
                    child: Text(sc.situation,
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deep)),
                  ),
                  const SizedBox(height: 14),
                  Text('What would you do?',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  for (final idx in _order) _optionTile(sc, idx),
                  if (answered) ...[
                    const SizedBox(height: 6),
                    AppCard(
                      shadow: false,
                      borderColor: AppColors.primary,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded,
                              color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(sc.options[_selected!].feedback,
                                style: GoogleFonts.poppins(
                                    fontSize: 13.5, height: 1.5)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: _q == _scenarios.length - 1 ? 'Finish' : 'Next situation',
              onPressed: answered ? _next : null,
            ),
          ],
        );
      case _Stage.result:
        final r = _result!;
        return GameResultView(
          stats: [
            MapEntry('Total situations', '${r.totalQuestions}'),
            MapEntry('Score', '${r.score} / ${r.maxScore}'),
            MapEntry('Completed', 'Yes'),
          ],
          note:
              'This score comes from a simple practice activity with predefined '
              'rules. It is not a clinical measure or a diagnosis.',
          onRestart: _start,
          onBack: () => Navigator.of(context).pop(),
        );
    }
  }

  Widget _optionTile(_Scenario sc, int idx) {
    final o = sc.options[idx];
    final answered = _selected != null;
    final isSel = _selected == idx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSel ? AppColors.lightLavender : AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: isSel ? AppColors.primary : AppColors.lightLavender,
              width: isSel ? 1.8 : 1.2),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: answered ? null : () => _select(idx),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(o.text,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            height: 1.45,
                            color: answered && !isSel
                                ? AppColors.textSecondary
                                : AppColors.text)),
                  ),
                  if (isSel)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
