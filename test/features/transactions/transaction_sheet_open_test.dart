import 'dart:async';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/repositories/category_repository.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/domain/usecases/transaction_actions.dart';
import 'package:trakki/shared/widgets/display/transaction_tile.dart';
import 'package:trakki/shared/widgets/inputs/app_choice_chip.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

import '../../support/app_test_cleanup.dart';
import '../budget/budget_test_harness.dart';

/// The real categories, but none arrive until [_gate] opens.
class _SlowCategories extends Fake implements CategoryRepository {
  _SlowCategories(this._inner, this._gate);

  final CategoryRepository _inner;
  final Future<void> _gate;

  @override
  Stream<List<Category>> watchAll() async* {
    await _gate;
    yield* _inner.watchAll();
  }
}

/// The transaction sheet opens at its full height with its final title, and
/// always with the latest categories.
void main() {
  late BudgetHarness h;
  late DateTime now;

  // The real font: its line heights decide the sheet's height.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() {
    h = BudgetHarness();
    now = budgetNow;
  });

  /// The whole app on Overview, on a phone tall enough that the sheet never
  /// reaches its height limit, which would hide a change in height.
  Future<void> launch(
    WidgetTester tester, {
    double textScale = 1,
    Future<void>? categoriesGate,
  }) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          clockProvider.overrideWithValue(() => now),
          if (categoriesGate != null)
            categoryRepositoryProvider.overrideWithValue(
              _SlowCategories(
                h.data.read(categoryRepositoryProvider),
                categoriesGate,
              ),
            ),
        ],
        child: const TrakkiApp(),
      ),
    );
    unmountOnTearDown(tester);
    await h.settle(tester);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );
    await h.settle(tester);
  }

  final addButton = find.byTooltip('Add transaction');
  final sheet = find.byType(AppSheetBody);
  Finder chip(String label) => find.widgetWithText(AppChoiceChip, label);

  /// Taps [target], then checks the sheet's title and height in every frame
  /// from its first until long after it has finished sliding in.
  Future<void> expectSteadyOpen(
    WidgetTester tester,
    Finder target, {
    required String title,
  }) async {
    await tester.tap(target);
    await tester.pump();
    final frames = <String>[];
    for (var i = 0; i < 40; i++) {
      final body = tester.widget<AppSheetBody>(sheet);
      frames.add('${body.title}, ${tester.getSize(sheet).height} dp');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(frames.first, startsWith('$title,'));
    expect(frames.toSet(), hasLength(1), reason: 'The sheet jumped: $frames');
    expect(tester.takeException(), isNull);
  }

  Future<void> closeSheet(WidgetTester tester) async {
    await tester.tapAt(const Offset(20, 20));
    await h.settle(tester);
    expect(sheet, findsNothing);
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('adding from Overview, then Budget, never jumps, text scale '
        '$scale', (tester) async {
      await h.onboard(tester);
      await launch(tester, textScale: scale);
      // The first open since the app started.
      await expectSteadyOpen(tester, addButton, title: 'Add expense');
      await closeSheet(tester);
      await goTo(tester, 'Budget');
      await expectSteadyOpen(tester, addButton, title: 'Add expense');
    });

    testWidgets('editing never jumps, text scale $scale', (tester) async {
      await h.onboard(tester);
      final savings = await h.categoryId(tester, 'Savings');
      await h.run(
        tester,
        () => h.data
            .read(transactionActionsProvider)
            .add(
              TransactionDraft(
                type: TransactionType.expense,
                amount: const Money(50000),
                occurredOn: DateTime.utc(2026, 11, 5),
                categoryId: savings,
              ),
            ),
      );
      await launch(tester, textScale: scale);
      await goTo(tester, 'Activity');
      await expectSteadyOpen(
        tester,
        find.byType(TransactionTile),
        title: 'Edit savings deposit',
      );
    });
  }

  testWidgets('a tap before the categories have loaded opens no half-ready '
      'sheet', (tester) async {
    await h.onboard(tester);
    final gate = Completer<void>();
    await launch(tester, categoriesGate: gate.future);

    await tester.tap(addButton);
    await tester.pump();
    expect(sheet, findsNothing);

    gate.complete();
    await h.settle(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
  });

  testWidgets('categories added, archived, or restored since the last open '
      'show at once', (tester) async {
    await h.onboard(tester);
    final wants = await h.categoryId(tester, 'Wants');
    await launch(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Wants'), findsOneWidget);
    await closeSheet(tester);

    final categories = h.data.read(categoryActionsProvider);
    await h.run(tester, () => categories.archive(wants));
    await h.settle(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Wants'), findsNothing);
    await closeSheet(tester);

    await h.run(tester, () => categories.restore(wants));
    await h.settle(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Wants'), findsOneWidget);
    await closeSheet(tester);

    await h.run(
      tester,
      () => categories.add(
        const CategoryDraft(
          name: 'Books',
          kind: CategoryKind.spending,
          iconKey: 'wallet',
          colorKey: 'pink',
        ),
      ),
    );
    await h.settle(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Books'), findsOneWidget);
  });

  testWidgets('after a backup restore the sheet offers the restored '
      'categories', (tester) async {
    await h.onboard(tester);
    final backup = await h.run(
      tester,
      () => h.data.read(backupReaderProvider).readAll(),
    );
    final wants = await h.categoryId(tester, 'Wants');
    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(wants),
    );
    await launch(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Wants'), findsNothing);
    await closeSheet(tester);

    await h.run(
      tester,
      () => h.data.read(backupWriterProvider).replaceAll(backup),
    );
    ProviderScope.containerOf(tester.element(addButton))
        .read(dataEpochProvider.notifier)
        .dataReplaced();
    await h.settle(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(chip('Wants'), findsOneWidget);
  });

  testWidgets('the date is today again when the app stays open past midnight', (
    tester,
  ) async {
    await h.onboard(tester);
    await launch(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(find.text('Nov 20, 2026'), findsOneWidget);
    await closeSheet(tester);

    now = budgetNow.add(const Duration(days: 1));
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    expect(find.text('Nov 21, 2026'), findsOneWidget);
  });

  testWidgets('a category change while adding never overwrites typing', (
    tester,
  ) async {
    await h.onboard(tester);
    final wants = await h.categoryId(tester, 'Wants');
    await launch(tester);
    await expectSteadyOpen(tester, addButton, title: 'Add expense');
    await h.type(tester, 'Amount', '12');
    await h.type(tester, 'Note (optional)', 'Lun');

    await h.run(
      tester,
      () => h.data.read(categoryActionsProvider).archive(wants),
    );
    await h.settle(tester);
    expect(chip('Wants'), findsNothing);
    // Two decimals, because the focus moved on to the note.
    expect(BudgetHarness.fieldText(tester, 'Amount'), '12.00');
    expect(BudgetHarness.fieldText(tester, 'Note (optional)'), 'Lun');
  });
}
