import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_motion.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/utils/date_only.dart';
import '../../../../../data/providers.dart';
import '../../../../../shared/widgets/navigation/app_page_indicator.dart';
import '../../providers/onboarding_controller.dart';
import '../../providers/onboarding_state.dart';
import '../restore_backup_button.dart';
import 'plan_demo.dart';
import 'tour_controls.dart';
import 'tour_demo_frame.dart';
import 'tour_guide_images.dart';
import 'tour_page.dart';
import 'tour_playback.dart';
import 'track_demo.dart';
import 'welcome_demo.dart';

/// The three intro pages before setup. The current page lives in
/// `OnboardingController` (`tourPage`): swipes report it, and the Next and
/// back actions change it there, which moves the pages. Only the current
/// page plays its illustration.
class IntroTour extends ConsumerStatefulWidget {
  const IntroTour({super.key});

  @override
  ConsumerState<IntroTour> createState() => _IntroTourState();
}

class _IntroTourState extends ConsumerState<IntroTour> {
  static const EdgeInsets _sides = EdgeInsets.symmetric(
    horizontal: AppSpacing.screenPadding,
  );

  late final PageController _pages = PageController(
    initialPage: ref.read(onboardingControllerProvider).tourPage,
  );

  TourGuideImages? _images;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_images != null) return;
    _images = TourGuideImages.of(context)..precache(context);
  }

  @override
  void dispose() {
    _images?.evict();
    _pages.dispose();
    super.dispose();
  }

  /// Moves the pages to [page] unless a swipe already put them there.
  void _show(int page) {
    if (!_pages.hasClients || _pages.page?.round() == page) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: AppMotion.duration,
        curve: AppMotion.curve,
      );
    }
  }

  Widget _demo(int index, {required bool active}) {
    final today = DateOnly.today(ref.watch(clockProvider));
    return TourDemoFrame(
      child: TourPlayback(
        active: active,
        builder: (context, clock) => switch (index) {
          0 => WelcomeDemo(clock: clock),
          1 => PlanDemo(clock: clock),
          _ => TrackDemo(clock: clock, today: today),
        },
      ),
    );
  }

  Widget _page(int index, {required bool active}) {
    final demo = _demo(index, active: active);
    return switch (index) {
      0 => TourPage(
        demo: demo,
        title: 'Welcome to Trakki',
        description:
            'A simple way to plan your money, track what you spend, and '
            'watch your savings grow.',
        extra: const RestoreBackupButton(),
      ),
      1 => TourPage(
        demo: demo,
        title: 'Plan every peso',
        description:
            'Split your income into categories like savings, wants and '
            'family support, each with its own budget.',
      ),
      _ => TourPage(
        demo: demo,
        title: 'Track as you go',
        description:
            'Log an expense in a few taps and see right away how each '
            'category is doing.',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(
      onboardingControllerProvider.select((s) => s.tourPage),
    );
    final controller = ref.read(onboardingControllerProvider.notifier);
    ref.listen(
      onboardingControllerProvider.select((s) => s.tourPage),
      (_, next) => _show(next),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: PageView(
            controller: _pages,
            onPageChanged: controller.showTourPage,
            children: [
              // Padded inside each page, so a swipe moves edge to edge.
              for (var i = 0; i < OnboardingState.tourPageCount; i++)
                Padding(
                  padding: _sides,
                  child: _page(i, active: i == page),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AppPageIndicator(
            current: page,
            count: OnboardingState.tourPageCount,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: _sides,
          child: TourControls(
            isLastPage: page == OnboardingState.tourPageCount - 1,
            onNext: controller.nextTourPage,
            onFinish: controller.next,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
