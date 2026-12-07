import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/game_result_model.dart';
import '../../../shared/components/game_components.dart';
import '../../../state/assessment_session.dart';

enum _Stage { intro, playing, result }

enum _Phase { waiting, signal, feedback }

class ReactionTimeScreen extends StatefulWidget {
  const ReactionTimeScreen({super.key});

  @override
  State<ReactionTimeScreen> createState() => _ReactionTimeScreenState();
}

class _ReactionTimeScreenState extends State<ReactionTimeScreen> {
  static const int trials = 5;
  static const int responseWindowMs = 3000;

  final _rand = Random();
  final _watch = Stopwatch();
  Timer? _waitTimer;
  Timer? _missTimer;
  Timer? _fbTimer;

  _Stage _stage = _Stage.intro;
  _Phase _phase = _Phase.waiting;
  int _done = 0;
  int _errors = 0;
  int _missed = 0;
  final List<int> _rts = [];
  String _feedback = '';
  PvtResult? _result;

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _waitTimer?.cancel();
    _missTimer?.cancel();
    _fbTimer?.cancel();
  }

  void _start() {
    _cancelTimers();
    _done = 0;
    _errors = 0;
    _missed = 0;
    _rts.clear();
    _result = null;
    setState(() => _stage = _Stage.playing);
    _beginWait();
  }

  void _beginWait() {
    if (!mounted) return;
    setState(() => _phase = _Phase.waiting);
    final delay = 2000 + _rand.nextInt(3001); // 2–5 s
    _waitTimer = Timer(Duration(milliseconds: delay), _showSignal);
  }

  void _showSignal() {
    if (!mounted) return;
    setState(() => _phase = _Phase.signal);
    _watch
      ..reset()
      ..start();
    _missTimer =
        Timer(const Duration(milliseconds: responseWindowMs), _onMiss);
  }

  void _onMiss() {
    if (!mounted || _phase != _Phase.signal) return;
    _watch.stop();
    _missed++;
    _done++;
    _showFeedback('Missed – tap as soon as you see the signal');
  }

  void _tap() {
    switch (_phase) {
      case _Phase.waiting:
        _waitTimer?.cancel();
        _errors++;
        _showFeedback('Too early! Wait for the signal.');
        break;
      case _Phase.signal:
        _missTimer?.cancel();
        _watch.stop();
        final rt = _watch.elapsedMilliseconds;
        _rts.add(rt);
        _done++;
        _showFeedback('$rt ms');
        break;
      case _Phase.feedback:
        break;
    }
  }

  void _showFeedback(String msg) {
    setState(() {
      _feedback = msg;
      _phase = _Phase.feedback;
    });
    _fbTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_done < trials) {
        _beginWait();
      } else {
        _finish();
      }
    });
  }

  void _finish() {
    PvtResult? r;
    if (_rts.isNotEmpty) {
      r = PvtResult.fromTrials(
          reactionTimesMs: _rts, errors: _errors, missed: _missed);
      context.read<AssessmentSession>().setPvt(r);
    }
    setState(() {
      _result = r;
      _stage = _Stage.result;
    });
  }

  @override
  Widget build(BuildContext context) =>
      GamePage(title: 'Reaction Time (PVT)', child: _body());

  Widget _body() {
    switch (_stage) {
      case _Stage.intro:
        return GameIntroView(
          icon: Icons.bolt_rounded,
          title: 'Reaction Time (PVT)',
          purpose:
              'Measures reaction speed and sustained attention – how quickly you '
              'respond to a signal.',
          duration: '1 minute',
          instructions: const [
            'A calm purple screen asks you to wait.',
            'After a random delay the screen turns dark and shows TAP NOW. Tap anywhere as fast as you can.',
            'Tapping before the signal counts as an error. Not tapping within 3 seconds counts as missed.',
            'There are 5 rounds.',
          ],
          onStart: _start,
        );
      case _Stage.playing:
        final signal = _phase == _Phase.signal;
        final Color bg = signal ? AppColors.deep : AppColors.lightLavender;
        final Color fg = signal ? Colors.white : AppColors.deep;
        final String big = switch (_phase) {
          _Phase.waiting => 'Wait for the signal…',
          _Phase.signal => 'TAP NOW!',
          _Phase.feedback => _feedback,
        };
        return Column(
          children: [
            GameProgressHeader(
                label:
                    'Round ${min(_done + 1, trials)} of $trials · Early taps: $_errors · Missed: $_missed',
                value: _done / trials),
            const SizedBox(height: 16),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _tap(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 80),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(big,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontSize: signal ? 44 : 24,
                              fontWeight: FontWeight.w700,
                              color: fg)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      case _Stage.result:
        final r = _result;
        if (r == null) {
          return GameResultView(
            success: false,
            heading: 'No valid reaction recorded',
            stats: const [],
            note:
                'Every round was either an early tap or a missed signal, so no '
                'reaction time could be measured. Please try again.',
            onRestart: _start,
            onBack: () => Navigator.of(context).pop(),
          );
        }
        return GameResultView(
          stats: [
            MapEntry('Average reaction time',
                '${r.avgReactionMs.toStringAsFixed(0)} ms'),
            MapEntry('Fastest', '${r.fastestMs} ms'),
            MapEntry('Slowest', '${r.slowestMs} ms'),
            MapEntry('Early taps (errors)', '${r.errors}'),
            MapEntry('Missed responses', '${r.missed}'),
            MapEntry('Valid responses', '${r.reactionTimesMs.length}'),
          ],
          onRestart: _start,
          onBack: () => Navigator.of(context).pop(),
        );
    }
  }
}
