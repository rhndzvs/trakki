import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_theme.dart';
import 'package:trakki/core/widgets/settings_form.dart';
import 'package:trakki/core/widgets/settings_controllers.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  /// What each save would store, as a plan draft.
  late List<PlanDraft> submitted;

  Future<void> pumpForm(WidgetTester tester) async {
    submitted = [];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsForm(
              fields: () =>
                  SettingsControllers.forDraft(internDraft(dailyRate: null)),
              submitLabel: 'Save',
              onSubmit: (f) async =>
                  submitted.add(f.input.toPlanDraft(internDraft())!),
            ),
          ),
        ),
      ),
    );
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts from the Intern defaults', (tester) async {
    await pumpForm(tester);
    expect(find.text('Nov 3, 2026'), findsOneWidget);
    expect(find.text('May 3, 2027'), findsOneWidget);
    expect(find.text('220'), findsOneWidget);
    expect(find.text('1760'), findsOneWidget);
    // 7 months and their weekdays, worked out live.
    expect(find.text('7'), findsOneWidget);
    expect(find.text('130'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('The other 20% goes to Savings.'), findsOneWidget);
  });

  testWidgets('saves with an empty daily rate', (tester) async {
    await pumpForm(tester);
    await tapSave(tester);
    expect(submitted, hasLength(1));
    expect(submitted.single.defaultDailyRate, isNull);
    expect(
      submitted.single.categories.first.toRule(),
      const PerDayRule(ratePerDay: 22000, monthlyCap: 176000),
    );
  });

  testWidgets('saves typed values as centavos and percentages', (tester) async {
    await pumpForm(tester);
    await tester.enterText(field('Daily rate (optional)'), '500.50');
    await tester.enterText(field('Wants'), '12.5');
    await tapSave(tester);
    expect(submitted.single.defaultDailyRate, 50050);
    expect(submitted.single.categories[2].defaultPct, 1250);
  });

  testWidgets('over 100% shows the error banner and blocks saving', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(field('Savings'), '50');
    await tester.enterText(field('Wants'), '30');
    await tester.pump();
    expect(
      find.text(
        'Allocations total 110%. Reduce one category so the total is 100% '
        'or less.',
      ),
      findsOneWidget,
    );
    await tapSave(tester);
    expect(submitted, isEmpty);
  });

  testWidgets('bad input shows a message under the field', (tester) async {
    await pumpForm(tester);
    await tester.enterText(field('Savings'), '101');
    await tester.enterText(field('Cost per onsite day'), '');
    await tapSave(tester);
    expect(find.text('Use a value from 0 to 100.'), findsOneWidget);
    expect(find.text('Enter an amount.'), findsOneWidget);
    expect(submitted, isEmpty);
  });
}
