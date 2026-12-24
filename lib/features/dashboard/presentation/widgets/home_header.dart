import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/greeting.dart';
import '../../../../shared/widgets/display/profile_avatar.dart';
import '../screens/profile_screen.dart';

/// Home's title: the profile circle, a greeting for the phone's local time,
/// and the name under it (PRD 6.13).
///
/// Not an app bar: that is one line of fixed height, and large text needs
/// more. The top right stays free for a notification button.
class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  /// The circle and its gap. The free top right corner is the same size.
  static const double _sideWidth = AppSpacing.minTouchTarget + AppSpacing.md;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The app can come back hours later with nothing else to redraw it.
    // build() reads the clock again.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _openProfile() {
    // "Name saved" from a moment ago could cover the screen's buttons.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.push(ProfileScreen.path);
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(
      settingsStreamProvider.select((s) => s.value?.profileName),
    );
    final now = ref.watch(clockProvider)().toLocal();
    final greeting = Greeting.forHour(now.hour);
    final avatar = ProfileAvatar(name: name, onTap: _openProfile);
    final text = _GreetingText(greeting: greeting, name: name);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.sectionGap,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final besideWidth = constraints.maxWidth - 2 * _sideWidth;
          if (_longestWord(context, greeting) <= besideWidth) {
            return Row(
              children: [
                avatar,
                const SizedBox(width: AppSpacing.md),
                Expanded(child: text),
                const SizedBox(width: _sideWidth),
              ],
            );
          }
          // Large text on a small phone: a word would break in the middle
          // beside the circle, so the text gets the full width below it.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(height: AppSpacing.sm),
              text,
            ],
          );
        },
      ),
    );
  }

  /// Width of the widest word of [greeting] at the user's text size.
  static double _longestWord(BuildContext context, String greeting) {
    final painter = TextPainter(
      text: TextSpan(
        text: greeting,
        style: DefaultTextStyle.of(context).style.merge(AppTextStyles.headline),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }
}

class _GreetingText extends StatelessWidget {
  const _GreetingText({required this.greeting, required this.name});

  final String greeting;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(greeting, style: AppTextStyles.headline),
        ),
        if (name != null)
          Text(
            name,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
