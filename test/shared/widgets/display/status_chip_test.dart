import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/status_chip.dart';
import 'package:trakki/shared/widgets/display/status_style.dart';

import '../widget_harness.dart';

void main() {
  // DESIGN.md section 11.
  const expected = {
    CategoryStatus.ok: (AppColors.success, AppIcons.checkCircle),
    CategoryStatus.nearLimit: (AppColors.warning, AppIcons.warning),
    CategoryStatus.atLimit: (AppColors.textSecondary, AppIcons.gauge),
    CategoryStatus.over: (AppColors.danger, AppIcons.warningOctagon),
    CategoryStatus.inProgress: (AppColors.textSecondary, AppIcons.piggyBank),
    CategoryStatus.onTarget: (AppColors.success, AppIcons.checkCircle),
    CategoryStatus.behindTarget: (AppColors.warning, AppIcons.trendDown),
  };

  test('every status maps to the DESIGN color and icon', () {
    for (final MapEntry(key: status, value: (color, icon))
        in expected.entries) {
      expect(
        StatusStyle.colorOf(status, AppPalette.light),
        color,
        reason: status.name,
      );
      expect(StatusStyle.iconOf(status), icon, reason: status.name);
    }
  });

  testWidgets('shows icon plus text, never color alone', (tester) async {
    await pumpInApp(
      tester,
      const StatusChip(label: 'Over by ₱320.00', status: CategoryStatus.over),
    );

    expect(find.text('Over by ₱320.00'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(AppIcons.warningOctagon));
    expect(icon.color, AppColors.danger);
  });

  testWidgets('no status: a neutral label without an icon', (tester) async {
    await pumpInApp(tester, const StatusChip(label: 'Not set', status: null));

    expect(find.text('Not set'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });
}
