import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/providers/intro_seen_provider.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/settings_provider.dart';
import 'intro_slide.dart';
import 'page_dots.dart';
import 'split_preview.dart';

/// Three intro slides, shown on first launch before setup and again from
/// Settings > Replay intro.
///
/// On first launch, finishing or skipping saves that the intro was seen and
/// the router moves on to Setup. On a replay it just closes.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final _pages = PageController();
  int _page = 0;
  bool _finishing = false;

  static const _slides = [
    IntroSlide(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Plan your internship allowance',
      body:
          'Trakki works out your allowance for each month, splits it into '
          'budgets, and keeps track of what you spend and save.',
    ),
    IntroSlide(
      icon: Icons.pie_chart_rounded,
      title: 'How the budget split works',
      body:
          'Commute money is set aside first. The rest is shared between '
          "Savings, Wants and Family Support, and anything you don't share "
          'goes to Savings.',
      extra: SplitPreview(),
    ),
    IntroSlide(
      icon: Icons.lock_rounded,
      title: 'Your data stays on your phone',
      body:
          'No account and no internet needed. Everything is saved on this '
          'device only, and you can back it up to a file from Settings.',
    ),
  ];

  bool get _isLast => _page == _slides.length - 1;

  /// True when setup is already done, so this is a replay from Settings.
  bool get _isReplay => ref.read(settingsProvider).value != null;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    final duration = AppMotion.of(context);
    if (duration == Duration.zero) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page, duration: duration, curve: AppMotion.curve);
    }
  }

  Future<void> _finish() async {
    if (_isReplay) {
      context.canPop() ? context.pop() : context.go(AppRoutes.home);
      return;
    }
    // Opened again from setup's first step: return to it as it was.
    if (ref.read(introSeenProvider).value ?? false) {
      context.canPop() ? context.pop() : context.go(AppRoutes.setup);
      return;
    }
    setState(() => _finishing = true);
    try {
      // The router opens Setup as soon as this is saved.
      await ref.read(appStateRepositoryProvider).setIntroSeen();
    } catch (_) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't continue. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the button label if setup state changes.
    ref.watch(settingsProvider);
    return PopScope(
      // System back steps through the slides before leaving them.
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      // Keeps its space on the last slide so nothing jumps,
                      // but is then neither tappable nor read out.
                      child: Visibility(
                        visible: !_isLast,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: TextButton(
                          onPressed: _finishing ? null : _finish,
                          child: const Text('Skip'),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (p) => setState(() => _page = p),
                      children: _slides,
                    ),
                  ),
                  PageDots(count: _slides.length, current: _page),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    child: FilledButton(
                      onPressed: _finishing
                          ? null
                          : (_isLast ? _finish : () => _goTo(_page + 1)),
                      child: Text(
                        !_isLast
                            ? 'Next'
                            : (_isReplay ? 'Done' : 'Get started'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
