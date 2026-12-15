import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the label and calls onPressed', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppButton(label: 'Continue', onPressed: () => taps++),
    );

    await tester.tap(find.text('Continue'));
    expect(taps, 1);
  });

  testWidgets('is at least 48 dp tall', (tester) async {
    await pumpInApp(tester, AppButton(label: 'Go', onPressed: () {}));

    expect(
      tester.getSize(find.byType(AppButton)).height,
      greaterThanOrEqualTo(AppSpacing.minTouchTarget),
    );
  });

  testWidgets('shows a leading icon', (tester) async {
    await pumpInApp(
      tester,
      AppButton(label: 'Add', icon: AppIcons.plus, onPressed: () {}),
    );

    expect(find.byIcon(AppIcons.plus), findsOneWidget);
  });

  testWidgets('loading shows a spinner and blocks taps', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppButton(label: 'Save', isLoading: true, onPressed: () => taps++),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(taps, 0);
  });

  testWidgets('each variant uses its own colors', (tester) async {
    Color? background(AppButtonVariant variant) {
      final button = tester.widget<TextButton>(find.byType(TextButton));
      return button.style!.backgroundColor!.resolve({});
    }

    for (final (variant, expected) in [
      (AppButtonVariant.primary, AppColors.primary),
      (AppButtonVariant.tonal, AppColors.primaryContainer),
      (AppButtonVariant.text, Colors.transparent),
    ]) {
      await pumpInApp(
        tester,
        AppButton(label: 'X', variant: variant, onPressed: () {}),
      );
      expect(background(variant), expected, reason: variant.name);
    }
  });

  testWidgets('a disabled button does not respond', (tester) async {
    await pumpInApp(tester, const AppButton(label: 'Off', onPressed: null));

    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
  });
}
