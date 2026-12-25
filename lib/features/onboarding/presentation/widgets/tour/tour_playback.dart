import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'tour_steps.dart';

/// The time of one tour page, handed to its illustration by [TourPlayback].
class TourClock {
  const TourClock({
    required this.elapsed,
    required this.step,
    this.isStill = false,
  });

  /// Time since the page started playing, for the mascot. It changes on every
  /// frame until the page's end, where it stays.
  final ValueListenable<Duration> elapsed;

  /// The cards' progress, 0 to [TourSteps.full], where it stays. It only
  /// notifies when the step changes, so finished cards never rebuild.
  final ValueListenable<int> step;

  /// Reduce motion is on: show the finished frame, with the mascot at rest.
  final bool isStill;
}

/// Runs the clock of one tour illustration, once, from the start to [end].
/// There it stops and holds the finished frame, and nothing runs anymore.
///
/// The clock runs only while [active] (the page is current), the splash no
/// longer hides the app, the app is in the foreground, and reduce motion is
/// off. Otherwise it is stopped and rewound, so a page always plays from the
/// beginning when it comes back. With reduce motion on it never runs and the
/// clock stays at the finished frame. There are no timers.
class TourPlayback extends StatefulWidget {
  const TourPlayback({
    required this.active,
    required this.end,
    required this.builder,
    super.key,
  });

  final bool active;

  /// When everything on the page has finished moving.
  final Duration end;
  final Widget Function(BuildContext context, TourClock clock) builder;

  @override
  State<TourPlayback> createState() => _TourPlaybackState();
}

class _TourPlaybackState extends State<TourPlayback>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);
  final ValueNotifier<int> _step = ValueNotifier(0);
  late final AppLifecycleListener _lifecycle;
  bool _inForeground = true;
  bool _reduceMotion = false;

  /// False while the splash hides the app (`SplashGate`).
  bool _uncovered = true;

  /// It has played to the end, so a rebuild must not start it again. Cleared
  /// when the page goes away.
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _inForeground = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inForeground = state == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _uncovered = Visibility.of(context);
    _sync();
  }

  @override
  void didUpdateWidget(TourPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _tick(Duration elapsed) {
    if (elapsed < widget.end) {
      _show(elapsed);
      return;
    }
    _finished = true;
    _ticker.stop();
    _show(widget.end);
  }

  void _show(Duration elapsed) {
    _elapsed.value = elapsed;
    _step.value = TourSteps.at(elapsed);
  }

  void _sync() {
    final run = widget.active && _uncovered && _inForeground && !_reduceMotion;
    if (run) {
      if (!_ticker.isActive && !_finished) {
        unawaited(_ticker.start());
      }
      return;
    }
    _finished = false;
    _ticker.stop();
    _show(_reduceMotion ? widget.end : Duration.zero);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker.dispose();
    _elapsed.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    TourClock(elapsed: _elapsed, step: _step, isStill: _reduceMotion),
  );
}
