import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/inputs/app_segmented_control.dart';

import '../widget_harness.dart';

void main() {
  const segments = [
    AppSegment(value: 'percent', label: 'Percent'),
    AppSegment(value: 'fixed', label: 'Fixed amount'),
  ];

  testWidgets('selected option: primaryContainer fill and a check icon', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AppSegmentedControl<String>(
        segments: segments,
        selected: 'percent',
        onChanged: (_) {},
      ),
    );

    expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    final selected = tester.widget<Material>(
      find
          .ancestor(of: find.text('Percent'), matching: find.byType(Material))
          .first,
    );
    expect(selected.color, AppColors.primaryContainer);
    expect(
      tester.getSemantics(find.text('Percent')),
      isSemantics(
        label: 'Percent',
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
      ),
    );
  });

  testWidgets('reports taps and is at least 48 dp tall', (tester) async {
    final picked = <String>[];
    await pumpInApp(
      tester,
      AppSegmentedControl<String>(
        segments: segments,
        selected: 'percent',
        onChanged: picked.add,
      ),
    );

    await tester.tap(find.text('Fixed amount'));
    expect(picked, ['fixed']);
    expect(
      tester.getSize(find.byType(AppSegmentedControl<String>)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
