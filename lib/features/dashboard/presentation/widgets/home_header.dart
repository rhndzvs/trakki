import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/greeting.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/profile_avatar.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../providers/dashboard_providers.dart';
import '../screens/notifications_screen.dart';

/// Home's title: today's date over a greeting for the phone's local time,
/// then the profile circle, which opens Settings (PRD 6.13), and the notification
/// bell (PRD 6.14).
///
/// Not an app bar: that is one line of fixed height, and large text needs
/// more.
class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  /// What the bell is called. Carries the count, because the dot is silent.
  static String bellLabel(int count) => switch (count) {
    0 => 'Notifications',
    1 => 'Notifications, 1 warning',
    _ => 'Notifications, $count warnings',
  };

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  /// The profile circle, the bell, and the gap before them.
  static const double _buttonsWidth =
      2 * AppSpacing.minTouchTarget + AppSpacing.md;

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

  void _open(String path) {
    // A message from a moment ago could cover the screen's content.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(
      settingsStreamProvider.select((s) => s.value?.profileName),
    );
    final now = ref.watch(clockProvider)().toLocal();
    final date = DateFormatter.today(now);
    final greeting = Greeting.line(now.hour, name);
    // None while Home loads or fails: the bell never claims what it does
    // not know.
    final alertCount = ref.watch(
      dashboardSummaryProvider.select((v) => v.value?.alerts.count ?? 0),
    );
    final avatar = ProfileAvatar(
      name: name,
      onTap: () => _open(SettingsScreen.path),
    );
    final bell = AppIconButton(
      icon: AppIcons.bell,
      semanticLabel: HomeHeader.bellLabel(alertCount),
      circled: true,
      showDot: alertCount > 0,
      onPressed: () => _open(NotificationsScreen.path),
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [avatar, bell],
    );
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.sectionGap,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final besideWidth = constraints.maxWidth - _buttonsWidth;
          final headline = context.textStyles.headline;
          TextStyle sized(double size) => headline.copyWith(fontSize: size);

          // The largest size that keeps the greeting on one row of [width],
          // or the smallest one, which then wraps.
          Widget textFor(double width) {
            var size = headline.fontSize!;
            while (size > AppTextStyles.greetingMinSize &&
                _measure(context, greeting, sized(size)).row > width) {
              size -= AppTextStyles.greetingStep;
            }
            return _GreetingText(
              date: date,
              greeting: greeting,
              greetingStyle: sized(size),
            );
          }

          final longestWord = math.max(
            _measure(context, date, context.textStyles.bodySmall).word,
            _measure(
              context,
              greeting,
              sized(AppTextStyles.greetingMinSize),
            ).word,
          );
          if (longestWord <= besideWidth) {
            return Row(
              children: [
                Expanded(child: textFor(besideWidth)),
                const SizedBox(width: AppSpacing.md),
                buttons,
              ],
            );
          }
          // Large text on a small phone: a word would be cut beside the
          // buttons, so the text gets the full width below them.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(alignment: AlignmentDirectional.centerEnd, child: buttons),
              const SizedBox(height: AppSpacing.sm),
              textFor(constraints.maxWidth),
            ],
          );
        },
      ),
    );
  }

  /// How wide [text] is on one row, and its widest word, both at the user's
  /// text size.
  static ({double row, double word}) _measure(
    BuildContext context,
    String text,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final widths = (row: painter.width, word: painter.minIntrinsicWidth);
    painter.dispose();
    return widths;
  }
}

class _GreetingText extends StatelessWidget {
  const _GreetingText({
    required this.date,
    required this.greeting,
    required this.greetingStyle,
  });

  final String date;
  final String greeting;
  final TextStyle greetingStyle;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(date, style: context.textStyles.bodySmall),
      Semantics(
        header: true,
        child: Text(greeting, style: greetingStyle),
      ),
    ],
  );
}
