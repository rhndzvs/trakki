import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_spacing.dart';
import 'speech_bubble.dart';
import 'tour_guide.dart';
import 'tour_guide_pose.dart';
import 'tour_playback.dart';

/// Tour page 1: the mascot says "Hi!". She bobs, waves, and talks
/// once, then stands still beside the bubble.
class WelcomeDemo extends StatelessWidget {
  const WelcomeDemo({required this.clock, super.key});

  final TourClock clock;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder(
      valueListenable: clock.elapsed,
      builder: (context, elapsed, _) {
        final pose = clock.isStill
            ? TourGuidePose.welcomeStill
            : TourGuidePose.welcome(elapsed);
        return Stack(
          children: [
            Positioned(
              left: AppSpacing.lg,
              bottom: AppSpacing.sm,
              child: TourGuide(pose: pose, height: AppTourSize.welcomeGuide),
            ),
            Positioned(
              right: AppSpacing.lg,
              top: AppSpacing.lg,
              child: SpeechBubble(text: 'Hi!', scale: pose.bubble),
            ),
          ],
        );
      },
    ),
  );
}
