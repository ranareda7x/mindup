import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/game_result_model.dart';
import '../../../shared/components/game_components.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../state/assessment_session.dart';

enum _Stage { intro, playing, result }

class _InkColor {
  final String name;
  final Color color;
  const _InkColor(this.name, this.color);
}

// Stimulus colours (game content, intentionally distinct from the app theme).
const _inkColors = [
  _InkColor('Red', Color(0xFFD32F2F)),
  _InkColor('Blue', Color(0xFF1976D2)),
  _InkColor('Green', Color(0xFF2E7D32)),
  _InkColor('Yellow', Color(0xFFF9A825)),
];

class StroopScreen extends StatefulWidget {
  const StroopScreen({super.key});

  @override
  State<StroopScreen> createState() => _StroopScreenState();
}

class _StroopScreenState extends State<StroopScreen> {
  static const int totalTrials = 20;

  final _rand = Random();
  final _watch = Stopwatch();
  _Stage _stage = _Stage.intro;
  int _index = 0;
  int _wordIdx = 0;
  int _inkIdx = 0;
  final List<int> _rts = [];
  final List<bool> _correct = [];
  StroopResult? _result;

  void _start() {
    _rts.clear();
    _correct.clear();
    _index = 0;
    _result = null;
    _newTrial();
    setState(() => _stage = _Stage.playing);
  }

  void _newTrial() {
    _inkIdx = _rand.nextInt(_inkColors.length);
    if (_rand.nextDouble() < 0.75) {
      // Incongruent: word differs from ink colour.
      var w = _rand.nextInt(_inkColors.length - 1);
      if (w >= _inkIdx) w++;
      _wordIdx = w;
    } else {
      _wordIdx = _inkIdx;
    }
    _watch
      ..reset()
      ..start();
  }

  void _answer(int choice) {
    _watch.stop();
    _rts.add(_watch.elapsedMilliseconds);
    _correct.add(choice == _inkIdx);
    _index++;
    if (_index >= totalTrials) {
      final r = StroopResult.fromTrials(
          reactionTimesMs: _rts, correct: _correct);
      context.read<AssessmentSession>().setStroop(r);
      setState(() {
        _result = r;
        _stage = _Stage.result;
      });
    } else {
      setState(_newTrial);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GamePage(title: 'Stroop Test', child: _body());
  }

  Widget _body() {
    switch (_stage) {
      case _Stage.intro:
        return GameIntroView(
          icon: Icons.palette_rounded,
          title: 'Stroop Test',
          purpose:
              'Measures selective attention and cognitive control – how well you '
              'ignore distracting information.',
          duration: '1 minute',
          instructions: const [
            'A colour word appears, written in a coloured ink.',
            'Tap the button for the INK COLOUR – not what the word says.',
            'Answer as quickly and accurately as you can. There are 20 words.',
          ],
          onStart: _start,
        );
      case _Stage.playing:
        return Column(
          children: [
            GameProgressHeader(
                label: 'Word ${_index + 1} of $totalTrials',
                value: _index / totalTrials),
            const Spacer(),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 44),
              child: Center(
                child: Text(
                  _inkColors[_wordIdx].name.toUpperCase(),
                  style: GoogleFonts.poppins(
                      fontSize: 54,
                      fontWeight: FontWeight.w800,
                      color: _inkColors[_inkIdx].color),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Tap the colour of the ink',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.textSecondary)),
            const Spacer(),
            Row(children: [_btn(0), const SizedBox(width: 12), _btn(1)]),
            const SizedBox(height: 12),
            Row(children: [_btn(2), const SizedBox(width: 12), _btn(3)]),
          ],
        );
      case _Stage.result:
        final r = _result!;
        return GameResultView(
          stats: [
            MapEntry('Total questions', '${r.totalQuestions}'),
            MapEntry('Correct answers', '${r.correctAnswers}'),
            MapEntry('Incorrect answers', '${r.incorrectAnswers}'),
            MapEntry('Accuracy', '${r.accuracyPercent.toStringAsFixed(1)}%'),
            MapEntry('Average reaction time',
                '${r.avgReactionMs.toStringAsFixed(0)} ms'),
          ],
          onRestart: _start,
          onBack: () => Navigator.of(context).pop(),
        );
    }
  }

  Widget _btn(int i) {
    final c = _inkColors[i];
    return Expanded(
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _answer(i),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.lavender, width: 1.4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    width: 16,
                    height: 16,
                    decoration:
                        BoxDecoration(color: c.color, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Text(c.name,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deep)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
