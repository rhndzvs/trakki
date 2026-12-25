import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/setup_celebration_provider.dart';
import '../widgets/all_set/cheer_guide.dart';
import '../widgets/all_set/cheer_pose.dart';
import '../widgets/all_set/confetti.dart';

/// Shown once, right after setup is saved. The button and the system back
/// both end the celebration, and the router then opens Home.
class AllSetScreen extends ConsumerStatefulWidget {
  const AllSetScreen({super.key});

  @override
  ConsumerState<AllSetScreen> createState() => _AllSetScreenState();
}

class _AllSetScreenState extends ConsumerState<AllSetScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);

  /// Time played before the last pause. The clock continues from here, so
  /// coming back to the app never replays the confetti.
  Duration _played = Duration.zero;
  bool _inForeground = true;
  bool _reduceMotion = false;
  bool _confettiDone = false;
  List<ImageProvider> _pictures = const [];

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
    _pictures = CheerGuide.images(context);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  void _tick(Duration sinceStart) {
    _elapsed.value = _played + sinceStart;
    if (!_confettiDone && _elapsed.value >= AppCheerMotion.confettiEnd) {
      setState(() => _confettiDone = true);
    }
  }

  void _sync() {
    final run = _inForeground && !_reduceMotion;
    if (run == _ticker.isActive) return;
    if (run) {
      unawaited(_ticker.start());
    } else {
      _ticker.stop();
      _played = _elapsed.value;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker.dispose();
    _elapsed.dispose();
    // Frees the memory: this screen never shows again in this app start.
    for (final picture in _pictures) {
      unawaited(picture.evict());
    }
    super.dispose();
  }

  void _goHome() => ref.read(setupCelebrationProvider.notifier).end();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bars = media.viewPadding;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => _goHome(),
      child: MediaQuery(
        // The keyboard from the last setup step may still be closing. Laying
        // out as if it were gone keeps everything in place meanwhile.
        data: media.copyWith(viewInsets: EdgeInsets.zero, padding: bars),
        child: AppScaffold(
          padding: EdgeInsets.zero,
          body: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              if (!_reduceMotion && !_confettiDone)
                // From the real screen corners, behind the system bars too.
                Positioned(
                  left: -bars.left,
                  top: -bars.top,
                  right: -bars.right,
                  bottom: -bars.bottom,
                  child: Confetti(elapsed: _elapsed),
                ),
              _content(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() => Padding(
    // The same place as the main button on the setup steps.
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screenPadding,
      0,
      AppSpacing.screenPadding,
      AppSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Only she shrinks when space runs out.
              Flexible(child: _guide()),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: const Text(
                  "You're all set!",
                  style: AppTextStyles.display,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
        AppButton(label: 'Go to Home', onPressed: _goHome, expand: true),
      ],
    ),
  );

  Widget _guide() => ExcludeSemantics(
    child: RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ValueListenableBuilder(
          valueListenable: _elapsed,
          builder: (context, elapsed, _) => CheerGuide(
            pose: _reduceMotion ? CheerPose.still : CheerPose.at(elapsed),
          ),
        ),
      ),
    ),
  );
}
