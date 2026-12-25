import 'dart:async';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/app.dart';
import 'package:trakki/app/theme/app_text_styles.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/income_source.dart';
import 'package:trakki/domain/repositories/category_repository.dart';
import 'package:trakki/domain/repositories/income_source_repository.dart';
import 'package:trakki/features/settings/presentation/screens/settings_screen.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';

import '../../support/app_test_cleanup.dart';
import '../../support/open_settings.dart';
import '../budget/budget_test_harness.dart';

/// The real data, but nothing arrives until [gate] opens.
Stream<T> _after<T>(Future<void> gate, Stream<T> Function() source) async* {
  await gate;
  yield* source();
}

class _SlowCategories extends Fake implements CategoryRepository {
  _SlowCategories(this._inner, this._gate);

  final CategoryRepository _inner;
  final Future<void> _gate;

  @override
  Stream<List<Category>> watchActive() => _after(_gate, _inner.watchActive);

  @override
  Stream<List<Category>> watchAll() => _after(_gate, _inner.watchAll);
}

class _SlowSources extends Fake implements IncomeSourceRepository {
  _SlowSources(this._inner, this._gate);

  final IncomeSourceRepository _inner;
  final Future<void> _gate;

  @override
  Stream<List<IncomeSource>> watchActive() => _after(_gate, _inner.watchActive);

  @override
  Stream<List<IncomeSource>> watchAll() => _after(_gate, _inner.watchAll);
}

void main() {
  late BudgetHarness h;

  // The real font: its line heights decide the row heights.
  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'),
      );
    }
    await loader.load();
  });

  setUp(() => h = BudgetHarness());

  const titles = [
    'Income sources',
    'Categories',
    'Currency',
    'Month starts on',
    'Back up data',
  ];

  /// Where each row and its title sit on the screen.
  Map<String, Rect> layout(WidgetTester tester) => {
    for (final title in titles) ...{
      '$title row': tester.getRect(find.widgetWithText(AppListTile, title)),
      '$title text': tester.getRect(find.text(title)),
    },
  };

  Finder subtitle(String title, String text) => find.descendant(
    of: find.widgetWithText(AppListTile, title),
    matching: find.text(text),
  );

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('rows stay put when the counts arrive, text scale $scale', (
      tester,
    ) async {
      h.useTallPhone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await h.onboard(tester);

      final gate = Completer<void>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(h.db),
            clockProvider.overrideWithValue(budgetClock),
            categoryRepositoryProvider.overrideWithValue(
              _SlowCategories(
                h.data.read(categoryRepositoryProvider),
                gate.future,
              ),
            ),
            incomeSourceRepositoryProvider.overrideWithValue(
              _SlowSources(
                h.data.read(incomeSourceRepositoryProvider),
                gate.future,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SettingsScreen(),
          ),
        ),
      );
      unmountOnTearDown(tester);
      await h.settle(tester);

      // Still loading: no count at all, and never a made-up zero.
      expect(find.textContaining('active'), findsNothing);
      final before = layout(tester);

      gate.complete();
      await h.settle(tester);
      expect(subtitle('Income sources', '1 active'), findsOneWidget);
      expect(subtitle('Categories', '4 active'), findsOneWidget);
      expect(layout(tester), before);
      expect(tester.takeException(), isNull);
    });
  }

  group('coming back to Settings', () {
    Future<void> launch(WidgetTester tester) async {
      h.useTallPhone(tester);
      await h.onboard(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(h.db),
            clockProvider.overrideWithValue(budgetClock),
          ],
          child: const TrakkiApp(),
        ),
      );
      unmountOnTearDown(tester);
      await h.settle(tester);
    }

    Future<void> tapTab(WidgetTester tester, String tab) => tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
    );

    testWidgets('shows the counts in its first frame', (tester) async {
      await launch(tester);
      await openSettings(tester);
      await tapTab(tester, 'Home');
      await h.settle(tester);
      expect(find.byType(SettingsScreen), findsNothing);

      await tester.tap(find.byType(ProfileAvatar));
      for (
        var i = 0;
        i < 5 && find.byType(SettingsScreen).evaluate().isEmpty;
        i++
      ) {
        await tester.pump();
      }
      expect(subtitle('Income sources', '1 active'), findsOneWidget);
      expect(subtitle('Categories', '4 active'), findsOneWidget);
    });

    testWidgets('a change made while away shows the new count', (tester) async {
      await launch(tester);
      await openSettings(tester);
      await tapTab(tester, 'Budget');
      await h.settle(tester);

      final wants = await h.categoryId(tester, 'Wants');
      await h.run(
        tester,
        () => h.data.read(categoryActionsProvider).archive(wants),
      );
      await h.settle(tester);

      await openSettings(tester);
      expect(subtitle('Categories', '3 active'), findsOneWidget);
    });
  });
}
