import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/core/theme/app_text_styles.dart';
import 'package:trakki/core/widgets/section_card.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// Opens November 2026, the CLAUDE.md worked example when [rate] is set.
  Future<void> openNovember(WidgetTester tester, {int? rate = 50000}) async {
    await tester.runAsync(
      () => SettingsRepository(
        db,
      ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => rate)),
    );
    await pumpApp(tester, db);
    await goToTab(tester, 'Months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
  }

  Future<void> spend(WidgetTester tester, BudgetCategory c, int amount) async {
    await tester.runAsync(() async {
      final nov = (await MonthRepository(db).watchAll().first).first;
      await EntryRepository(db).add(
        nov.id,
        Entry(
          category: c,
          date: DateTime(2026, 11, 10),
          note: '',
          amount: amount,
        ),
      );
    });
    await settle(tester);
  }

  Text heroText(WidgetTester tester) => tester.widget<Text>(
    find.byWidgetPredicate(
      (w) => w is Text && w.style?.fontSize == AppTextStyles.heroValue.fontSize,
    ),
  );

  testWidgets('the hero shows what is left to spend, first on the page', (
    tester,
  ) async {
    await openNovember(tester);

    // Wants ₱1,648 + Family Support ₱2,472.
    expect(heroText(tester).data, '₱4,120.00');
    expect(find.text('Left to spend'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Left to spend: ₱4,120\.00\. ')),
      findsOneWidget,
    );
    // Then the allowance it comes from.
    expect(find.text('Allowance'), findsOneWidget);
    expect(find.text('₱500.00 × 20 days'), findsOneWidget);

    // Order: hero, commute, budget split, then the three categories.
    final top = tester.getTopLeft(find.text('Left to spend')).dy;
    final headings = tester
        .widgetList<CardHeading>(find.byType(CardHeading))
        .map((h) => ((h.child as Semantics).child! as Text).data)
        .toList();
    expect(headings, [
      'Commute',
      'Budget split',
      'Savings',
      'Wants',
      'Family Support',
    ]);
    final commute = find.ancestor(
      of: find.text('Commute'),
      matching: find.byType(CardHeading),
    );
    expect(top, lessThan(tester.getTopLeft(commute).dy));
  });

  testWidgets('left to spend updates live and turns into "over budget"', (
    tester,
  ) async {
    await openNovember(tester);

    await spend(tester, BudgetCategory.wants, 50000);
    expect(heroText(tester).data, '₱3,620.00');

    // Saving does not change what is left to spend.
    await spend(tester, BudgetCategory.savings, 100000);
    expect(heroText(tester).data, '₱3,620.00');

    // Family ₱4,000 of ₱2,472: ₱1,148 − ₱1,528 = ₱380 over.
    await spend(tester, BudgetCategory.familySupport, 400000);
    expect(find.text('Over budget by'), findsOneWidget);
    expect(heroText(tester).data, '₱380.00');
    expect(heroText(tester).style!.color, AppColors.error);
  });

  testWidgets('without a daily rate the hero asks for one', (tester) async {
    await openNovember(tester, rate: null);
    expect(heroText(tester).data, '₱0.00');
    expect(
      find.text('Add your daily rate below to plan this month.'),
      findsOneWidget,
    );
  });

  testWidgets('warnings show what happened, then the next step', (
    tester,
  ) async {
    await openNovember(tester);
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Onsite days'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Onsite days'),
      '9',
    );
    await settle(tester);

    expect(find.text('Commute is ₱220.00 over budget.'), findsOneWidget);
    expect(
      find.text(
        'Fewer onsite days would bring it back, or the extra comes out of '
        'your other spending.',
      ),
      findsOneWidget,
    );

    await spend(tester, BudgetCategory.wants, 150000); // 91% of ₱1,648
    expect(find.text('Wants has used over 90% of its budget.'), findsOneWidget);
    expect(
      find.text('Spend carefully for the rest of the month.'),
      findsOneWidget,
    );
  });

  testWidgets('month detail passes the accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openNovember(tester);
    await spend(tester, BudgetCategory.wants, 150000);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
