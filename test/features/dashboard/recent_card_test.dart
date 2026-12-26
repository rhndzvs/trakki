import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/features/dashboard/presentation/screens/overview_screen.dart';
import 'package:trakki/features/dashboard/presentation/widgets/recent_card.dart';
import 'package:trakki/features/dashboard/presentation/widgets/where_it_went_card.dart';
import 'package:trakki/features/transactions/presentation/screens/activity_screen.dart';
import 'package:trakki/features/transactions/presentation/widgets/transaction_sheet.dart';
import 'package:trakki/shared/widgets/display/money_text.dart';
import 'package:trakki/shared/widgets/display/transaction_tile.dart';

import 'dashboard_harness.dart';

/// "Recent" on Home (PRD 6.8). Today's period is Nov 3 - Dec 2, 2026.
void main() {
  late DashboardHarness h;

  setUp(() => h = DashboardHarness());

  Finder inCard(Finder f) =>
      find.descendant(of: find.byType(RecentCard), matching: f);

  /// The rows from top to bottom, as "Wants · Nov 10, 2026 -₱500.00".
  List<String> rows(WidgetTester tester) => [
    for (final tile in inCard(find.byType(TransactionTile)).evaluate())
      () {
        Finder inTile(Finder f) =>
            find.descendant(of: find.byWidget(tile.widget), matching: f);
        final second = tester
            .widgetList<Text>(inTile(find.byType(Text)))
            .firstWhere((t) => t.data!.contains(' · '));
        final money = tester.widget<MoneyText>(inTile(find.byType(MoneyText)));
        return '${second.data} ${money.formatter.formatSigned(money.money)}';
      }(),
  ];

  testWidgets('the 3 latest of this period, newest day first', (tester) async {
    await h.internReference(tester);
    await h.addExpense(tester, 'Wants', 10000, DateTime.utc(2026, 11, 5));
    await h.addExpense(tester, 'Wants', 20000, DateTime.utc(2026, 11, 12));
    await h.addExpense(tester, 'Savings', 30000, DateTime.utc(2026, 11, 8));
    await h.launch(tester);
    expect(rows(tester), [
      'Wants · Nov 12, 2026 -₱200.00',
      'Savings · Nov 8, 2026 +₱300.00',
      'Wants · Nov 5, 2026 -₱100.00',
    ]);
    expect(
      tester.getTopLeft(find.byType(RecentCard)).dy,
      greaterThan(tester.getBottomLeft(find.byType(WhereItWentCard)).dy),
    );

    await h.run(
      tester,
      () => h.data
          .read(transactionRepositoryProvider)
          .add(
            type: TransactionType.income,
            amount: const Money(100000),
            occurredOn: DateTime.utc(2026, 11, 15),
            note: 'Gift',
          ),
    );
    await h.settle(tester);
    expect(inCard(find.text('Gift')), findsOneWidget);
    expect(rows(tester), [
      'Income · Nov 15, 2026 +₱1,000.00',
      'Wants · Nov 12, 2026 -₱200.00',
      'Savings · Nov 8, 2026 +₱300.00',
    ]);
  });

  testWidgets('a deposit in an archived savings category is still a plus', (
    tester,
  ) async {
    await h.internReference(tester, commute: false);
    await h.addExpense(tester, 'Savings', 30000, DateTime.utc(2026, 11, 8));
    final savings = await h.categoryId(tester, 'Savings');
    await h.run(
      tester,
      () => h.data.read(categoryRepositoryProvider).archive(savings),
    );
    await h.launch(tester);
    expect(rows(tester), ['Savings · Nov 8, 2026 +₱300.00']);
  });

  testWidgets('no card without transactions in this period', (tester) async {
    await h.internReference(tester, commute: false);
    await h.addExpense(tester, 'Wants', 10000, DateTime.utc(2026, 10, 10));
    await h.launch(tester);
    expect(find.byType(WhereItWentCard), findsOneWidget);
    expect(find.byType(RecentCard), findsNothing);
  });

  testWidgets('a row opens the edit sheet', (tester) async {
    await h.internReference(tester, commute: false);
    await h.addExpense(tester, 'Wants', 10000, DateTime.utc(2026, 11, 5));
    await h.launch(tester);
    await tester.tap(inCard(find.byType(TransactionTile)));
    await h.settle(tester);
    expect(find.byType(TransactionSheet), findsOneWidget);
    expect(find.text('Edit expense'), findsOneWidget);
  });

  testWidgets('"See all" opens Activity on this period, and Back returns', (
    tester,
  ) async {
    await h.internReference(tester);
    await h.addExpense(tester, 'Wants', 10000, DateTime.utc(2026, 11, 5));
    await h.launch(tester);
    // Leave Activity on October first.
    await h.goTo(tester, 'Activity');
    await tester.tap(find.byTooltip('Previous period'));
    await h.settle(tester);
    expect(find.text('Oct 3 - Nov 2, 2026'), findsOneWidget);
    await h.goTo(tester, 'Home');

    await tester.tap(find.text(RecentCard.seeAllLabel));
    await h.settle(tester);
    expect(find.byType(ActivityScreen), findsOneWidget);
    expect(find.text('Nov 3 - Dec 2, 2026'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.byType(ActivityScreen), findsNothing);
  });
}
