import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/domain/plan/plan_domain.dart';
import 'package:trakki/features/months/presentation/month_card.dart';

import '../../../helpers/plan_fixtures.dart';

void main() {
  final intern = PlanFixture(internDraft());

  PlanMonthView view(
    int year,
    int month, {
    int? rate = 50000,
    int onsite = 0,
  }) => buildPlanMonthView(
    plan: intern.plan,
    categories: intern.categories,
    month: intern.month(
      MonthRef(year, month),
      income: rate,
      clearIncome: rate == null,
      workdays: 20,
      values: {'Commute': onsite},
    ),
    entries: const [],
  );

  Future<void> pumpCard(WidgetTester tester, PlanMonthView v) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MonthCard(view: v)),
        ),
      );

  testWidgets('shows month, dates, allowance, days and status', (tester) async {
    await pumpCard(tester, view(2026, 11));
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Nov 3, 2026 – Nov 30, 2026'), findsOneWidget);
    expect(find.text('₱10,000.00'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
  });

  testWidgets('asks for a daily rate when none is set', (tester) async {
    await pumpCard(tester, view(2026, 11, rate: null));
    expect(find.text('Not set'), findsOneWidget);
    expect(find.text('Add daily rate'), findsOneWidget);
  });

  testWidgets('flags commute over budget', (tester) async {
    await pumpCard(tester, view(2026, 11, onsite: 9));
    expect(find.text('Over budget'), findsOneWidget);
  });

  testWidgets('notes months outside the internship dates', (tester) async {
    await pumpCard(tester, view(2027, 6));
    expect(
      find.textContaining('Outside your internship dates'),
      findsOneWidget,
    );
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MonthCard(view: view(2026, 11), onTap: () => taps++),
        ),
      ),
    );
    await tester.tap(find.byType(MonthCard));
    expect(taps, 1);
  });
}
