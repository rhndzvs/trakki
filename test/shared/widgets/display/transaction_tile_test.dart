import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/transaction_tile.dart';

import '../widget_harness.dart';

void main() {
  const wants = Category(
    id: 'wants',
    name: 'Wants',
    kind: CategoryKind.spending,
    iconKey: 'shoppingBag',
    colorKey: 'lilac',
    sortOrder: 0,
    archived: false,
  );

  Transaction tx({
    TransactionType type = TransactionType.expense,
    int minor = 25000,
    String? note,
  }) => Transaction(
    id: 't1',
    type: type,
    amount: Money(minor),
    occurredOn: DateTime.utc(2026, 11, 3),
    categoryId: type == TransactionType.expense ? 'wants' : null,
    note: note,
  );

  Future<void> pumpTile(
    WidgetTester tester,
    Transaction t, {
    Category? category,
    VoidCallback? onTap,
  }) => pumpInApp(
    tester,
    SizedBox(
      width: 320,
      child: TransactionTile(transaction: t, category: category, onTap: onTap),
    ),
  );

  testWidgets('an expense: icon, note, category and date, minus amount', (
    tester,
  ) async {
    await pumpTile(tester, tx(note: 'Lunch'), category: wants);

    expect(find.byIcon(AppIcons.shoppingBag), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Wants · Nov 3, 2026'), findsOneWidget);
    expect(find.text('-₱250.00'), findsOneWidget);
  });

  testWidgets('received pay goes by its source, or its note', (tester) async {
    Future<void> pump(String? note) => pumpInApp(
      tester,
      TransactionTile(
        transaction: tx(
          type: TransactionType.income,
          minor: 700000,
          note: note,
        ),
        sourceName: 'Salary',
      ),
    );
    await pump(null);
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Pay · Nov 3, 2026'), findsOneWidget);
    expect(find.text('+₱7,000.00'), findsOneWidget);

    await pump('With bonus');
    expect(find.text('With bonus'), findsOneWidget);
    expect(find.text('Salary · Nov 3, 2026'), findsOneWidget);
  });

  testWidgets('dateLabel replaces the full date', (tester) async {
    await pumpInApp(
      tester,
      TransactionTile(
        transaction: tx(note: 'Lunch'),
        category: wants,
        dateLabel: 'Today',
      ),
    );
    expect(find.text('Wants · Today'), findsOneWidget);
    expect(find.textContaining('2026'), findsNothing);
  });

  testWidgets('without a note the category name is the title', (tester) async {
    await pumpTile(tester, tx(), category: wants);
    expect(find.text('Wants'), findsOneWidget);
  });

  testWidgets('income: income icon and a plus amount', (tester) async {
    await pumpTile(tester, tx(type: TransactionType.income, minor: 100000));

    expect(find.byIcon(AppIcons.coins), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('+₱1,000.00'), findsOneWidget);
  });

  group('the sign and color of the amount', () {
    Category savings({required bool archived}) => Category(
      id: 'savings',
      name: 'Savings',
      kind: CategoryKind.savings,
      iconKey: 'piggyBank',
      colorKey: 'pink',
      sortOrder: 1,
      archived: archived,
    );

    /// The color of [amount], compared with the row's own colors.
    void expectColor(
      WidgetTester tester,
      String amount,
      Color Function(AppPalette colors) color,
    ) {
      final colors = tester.element(find.byType(TransactionTile)).colors;
      expect(
        tester.widget<Text>(find.text(amount)).style?.color,
        color(colors),
      );
    }

    for (final archived in [false, true]) {
      testWidgets('a savings deposit is a plus in the normal color'
          '${archived ? ', also when archived' : ''}', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpTile(
          tester,
          tx(minor: 50000),
          category: savings(archived: archived),
        );
        expect(find.text('-₱500.00'), findsNothing);
        expectColor(tester, '+₱500.00', (c) => c.textPrimary);
        // Screen readers hear the same amount.
        expect(find.bySemanticsLabel(RegExp(r'\+₱500\.00')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('-₱')), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('income is a plus in the success color', (tester) async {
      await pumpTile(tester, tx(type: TransactionType.income));
      expectColor(tester, '+₱250.00', (c) => c.success);
    });

    testWidgets('other expenses are a minus in the normal color', (
      tester,
    ) async {
      await pumpTile(tester, tx(), category: wants);
      expectColor(tester, '-₱250.00', (c) => c.textPrimary);
    });

    testWidgets('an expense without a known category is a minus', (
      tester,
    ) async {
      await pumpTile(tester, tx());
      expectColor(tester, '-₱250.00', (c) => c.textPrimary);
    });
  });

  testWidgets('long notes and huge amounts do not break the row', (
    tester,
  ) async {
    await pumpTile(
      tester,
      tx(note: 'A very long note ' * 20, minor: 999999999999),
      category: wants,
    );
    expect(tester.takeException(), isNull);
    final note = tester.widget<Text>(find.textContaining('A very long'));
    expect(note.overflow, TextOverflow.ellipsis);
    expect(note.maxLines, 1);
  });

  testWidgets('calls onTap', (tester) async {
    var taps = 0;
    await pumpTile(tester, tx(), category: wants, onTap: () => taps++);
    await tester.tap(find.byType(TransactionTile));
    expect(taps, 1);
  });
}
