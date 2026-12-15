import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/shared/widgets/buttons/app_button.dart';

import 'budget_test_harness.dart';

/// The commute rate belongs to each period (Task 8a): editing it in the
/// allocation sheet changes that period's cost only.
void main() {
  late BudgetHarness h;

  setUp(() => h = BudgetHarness());
  tearDown(() => h.dispose());

  Finder tileText(String category, String text) =>
      BudgetHarness.tileText(category, text);

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed !=
      null;

  /// Intern plan in 2026-11, copied into 2026-10 with 8 onsite days there.
  Future<void> setUp8DaysInOctober(WidgetTester tester) async {
    h.useTallPhone(tester);
    await h.onboard(tester);
    final repo = h.data.read(allocationRepositoryProvider);
    await h.run(tester, () => repo.copyAllocations('2026-11', '2026-10'));
    final commute = await h.categoryId(tester, 'Commute');
    await h.run(tester, () => repo.setUnits('2026-10', commute, 8));
    await h.open(tester);
    await h.type(tester, 'Workdays', '20');
  }

  testWidgets('a new rate updates Actual cost and this period only', (
    tester,
  ) async {
    await setUp8DaysInOctober(tester);

    await h.tapText(tester, 'Commute');
    expect(BudgetHarness.fieldText(tester, 'Cost per onsite day'), '220.00');
    // Inside the sheet: the daily-rate field behind it says the same.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(
          'Changes this period only. Later periods start from this rate.',
        ),
      ),
      findsOneWidget,
    );
    await h.type(tester, 'Onsite days', '8');
    expect(find.text('₱1,760.00'), findsWidgets);

    await h.type(tester, 'Cost per onsite day', '250');
    // 8 × ₱250. The plan itself did not change, so Save stays enabled.
    expect(find.text('₱2,000.00'), findsOneWidget);
    expect(saveEnabled(tester), isTrue);
    await h.tapText(tester, 'Save');

    expect(find.text('Save'), findsNothing);
    expect(tileText('Commute', 'Over by ₱240.00'), findsOneWidget);
    expect(
      (await h.allocation(tester, '2026-11', 'Commute')).unitRateMinor,
      25000,
    );

    // October kept its own rate: 8 × ₱220 is exactly the plan.
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(tileText('Commute', 'Used all of it'), findsOneWidget);
    expect(
      (await h.allocation(tester, '2026-10', 'Commute')).unitRateMinor,
      22000,
    );
    await h.close(tester);
  });

  testWidgets('an empty rate shows an error and blocks Save', (tester) async {
    await setUp8DaysInOctober(tester);

    await h.tapText(tester, 'Commute');
    await h.type(tester, 'Cost per onsite day', '');
    expect(find.text('Enter an amount.'), findsOneWidget);
    expect(saveEnabled(tester), isFalse);

    await h.type(tester, 'Cost per onsite day', '0');
    expect(saveEnabled(tester), isTrue);
    await h.close(tester);
  });
}
