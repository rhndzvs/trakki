import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/greeting.dart';
import '../../../../shared/widgets/display/profile_avatar.dart';
import 'profile_sheet.dart';

/// Home's title: a greeting for the phone's local time, and the profile
/// circle (PRD 6.13).
///
/// Not an app bar: that is one line of fixed height, and a long name or
/// large text needs more. The greeting wraps, and the circle keeps its place
/// at the top right.
class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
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

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(
      settingsStreamProvider.select((s) => s.value?.profileName),
    );
    final now = ref.watch(clockProvider)().toLocal();
    return Padding(
      // With the 48 dp circle, one line is as tall as other tabs' app bar.
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: Text(
                    Greeting.text(localTime: now, name: name),
                    style: AppTextStyles.headline,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          ProfileAvatar(
            name: name,
            onTap: () => ProfileSheet.open(context, name),
          ),
        ],
      ),
    );
  }
}
