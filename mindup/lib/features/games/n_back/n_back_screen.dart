import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/game_result_model.dart';
import '../../../shared/components/game_components.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../state/assessment_session.dart';

enum _Stage { intro, playing, result }

class NBackScreen extends StatefulWidget {
  const NBackScreen({super.key});

  @override
  State<NBackScreen> createState() => _NBackScreenState();
}

class _NBackScreenState extends State<NBackScreen> {
  static const int scoredTrials = 20;
  static const letters = [
    'B', 'C', 'D', 'F', 'G', 'H', 'K', 'L', 'M', 'N', 'P', 'R', 'S', 'T'
  ];

  final _rand = Random();
  final _watch = Stopwatch();
  Timer? _timer;

  _Stage _stage = _Stage.intro;
  int _level = 2;
  List<String> _seq = [];
  int _i = 0;
  int _correct = 0;
  int _noResponse = 0;
  bool _locked = false;
  bool? _lastCorrect;
  NBackResult? _result;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isWarmup => _i < _level;

  List<String> _generate() {
    final n = scoredTrials + _level;
    final s = <String>[];
    for (var i = 0; i < n; i++) {
      if (i >= _level && _rand.nextDouble() < 0.35) {
        s.add(s[i - _level]); // match
      } else {
        String l;
        do {
          l = letters[_rand.nextInt(letters.length)];
        } while (i >= _level && l == s[i - _level]);
        s.add(l);
      }
    }
    return s;
  }

  void _start() {
    _timer?.cancel();
    _seq = _generate();
    _i = 0;
    _correct = 0;
    _noResponse = 0;
    _locked = false;
    _lastCorrect = null;
    _result = null;
    _watch
      ..reset()
      ..start();
    setState(() => _stage = _Stage.playing);
    _beginTrial();
  }

  void _beginTrial() {
    _locked = false;
    _lastCorrect = null;
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: _isWarmup ? 2000 : 2500), _onTimeout);
    if (mounted) setState(() {});
  }

  void _onTimeout() {
    if (!mounted) return;
    if (!_isWarmup) _noResponse++;
    _advance();
  }

  void _answer(bool yes) {
    if (_locked || _isWarmup) return;
    _timer?.cancel();
    final isMatch = _seq[_i] == _seq[_i - _level];
    final ok = yes == isMatch;
    if (ok) _correct++;
    setState(() {
      _locked = true;
      _lastCorrect = ok;
    });
    _timer = Timer(const Duration(milliseconds: 400), _advance);
  }

  void _advance() {
    if (!mounted) return;
    _i++;
    if (_i >= _seq.length) {
      _finish();
    } else {
      _beginTrial();
    }
  }

  void _finish() {
    _timer?.cancel();
    _watch.stop();
    final r = NBackResult(
      totalTrials: scoredTrials,
      correctAnswers: _correct,
      noResponse: _noResponse,
      accuracyPercent: _correct / scoredTrials * 100,
      level: _level,
      completionTimeMs: _watch.elapsedMilliseconds,
      completedAt: DateTime.now(),
    );
    context.read<AssessmentSession>().setNBack(r);
    setState(() {
      _result = r;
      _stage = _Stage.result;
    });
  }

  @override
  Widget build(BuildContext context) =>
      GamePage(title: 'N-Back', child: _body());

  Widget _body() {
    switch (_stage) {
      case _Stage.intro:
        return GameIntroView(
          icon: Icons.grid_view_rounded,
          title: 'N-Back',
          purpose:
              'Measures working memory – your ability to hold and update '
              'information in mind.',
          duration: '1–2 minutes',
          instructions: [
            'Letters appear one at a time.',
            'Tap YES if the letter is the same as the one shown $_level step${_level == 1 ? '' : 's'} earlier, otherwise tap NO.',
            'The first $_level letter${_level == 1 ? '' : 's'} are just for memorising. Then $scoredTrials letters are scored.',
            'Not answering in time counts as a miss.',
          ],
          extra: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose a level',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, color: AppColors.deep)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('1-Back')),
                    ButtonSegment(value: 2, label: Text('2-Back')),
                  ],
                  selected: {_level},
                  onSelectionChanged: (s) => setState(() => _level = s.first),
                ),
              ),
            ],
          ),
          onStart: _start,
        );
      case _Stage.playing:
        final warm = _isWarmup;
        Color border = AppColors.lightLavender;
        if (_lastCorrect != null) {
          border = _lastCorrect! ? AppColors.primary : AppColors.error;
        }
        return Column(
          children: [
            GameProgressHeader(
                label: warm
                    ? 'Memorise… (${_i + 1}/$_level)'
                    : 'Trial ${_i - _level + 1} of $scoredTrials',
                value: _i / _seq.length),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: border, width: 4),
                boxShadow: AppColors.softShadow,
              ),
              child: Center(
                child: Text(_seq[_i],
                    style: GoogleFonts.poppins(
                        fontSize: 86,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deep)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              warm
                  ? 'Remember this letter'
                  : 'Same as $_level step${_level == 1 ? '' : 's'} ago?',
              style: GoogleFonts.poppins(
                  fontSize: 15, color: AppColors.textSecondary),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                    child: SecondaryButton(
                        label: 'No',
                        icon: Icons.close_rounded,
                        onPressed: (warm || _locked) ? null : () => _answer(false))),
                const SizedBox(width: 12),
                Expanded(
                    child: PrimaryButton(
                        label: 'Yes',
                        icon: Icons.check_rounded,
                        onPressed: (warm || _locked) ? null : () => _answer(true))),
              ],
            ),
          ],
        );
      case _Stage.result:
        final r = _result!;
        return GameResultView(
          stats: [
            MapEntry('Level', '${r.level}-Back'),
            MapEntry('Total trials', '${r.totalTrials}'),
            MapEntry('Correct answers', '${r.correctAnswers}'),
            MapEntry('Unanswered', '${r.noResponse}'),
            MapEntry('Accuracy', '${r.accuracyPercent.toStringAsFixed(1)}%'),
            MapEntry('Completion time',
                '${(r.completionTimeMs / 1000).toStringAsFixed(1)} s'),
          ],
          onRestart: _start,
          onBack: () => Navigator.of(context).pop(),
        );
    }
  }
}
