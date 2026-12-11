import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/data/app_database.dart';
import 'package:trakki/data/repositories/entry_repository.dart';
import 'package:trakki/data/repositories/month_repository.dart';
import 'package:trakki/data/repositories/settings_repository.dart';
import 'package:trakki/domain/domain.dart';

import 'core/theme/app_colors_test.dart' show contrast;
import 'helpers/app_harness.dart';
import 'helpers/test_database.dart';

/// Text that sits directly on the page background (not on a white card,
/// sheet or tint) must be at least 4.5:1 against it, so plain muted text is
/// never used there (DESIGN.md, "Page background and cards").
void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    await SettingsRepository(
      db,
    ).save(BudgetSettings.defaults().copyWith(defaultDailyRate: () => 50000));
    final nov = (await MonthRepository(db).watchAll().first).first;
    await MonthRepository(
      db,
    ).updateInputs(nov.id, nov.inputs.copyWith(onsiteDays: 10));
    await EntryRepository(db).add(
      nov.id,
      Entry(
        category: BudgetCategory.wants,
        date: DateTime(2026, 11, 5),
        note: 'Concert ticket',
        amount: 160000,
      ),
    );
  });

  /// Every visible piece of text whose painted background is the page,
  /// with its color, for the screen on show. Fails on any under 4.5:1.
  void checkPageText(WidgetTester tester, String screen) {
    final failures = <String>[];
    var checked = 0;
    for (final element in find.byType(RichText).evaluate()) {
      if (_isIcon(element)) continue;
      final background = _backgroundOf(element);
      if (background != AppColors.background) continue;
      final rich = element.widget as RichText;
      _visitText(rich.text, null, (text, color) {
        // Disabled text is translucent and exempt from WCAG contrast.
        if (text.trim().isEmpty || color == null || color.a < 1) return;
        checked++;
        final ratio = contrast(color, background!);
        if (ratio < 4.5) {
          failures.add('"$text" ${ratio.toStringAsFixed(2)}:1');
        }
      });
    }
    expect(checked, greaterThan(0), reason: '$screen: no page text found');
    expect(failures, isEmpty, reason: screen);
  }

  testWidgets('intro, every setup step and welcome', (tester) async {
    await pumpApp(tester, db, height: 4000);
    for (var i = 0; i < 3; i++) {
      checkPageText(tester, 'intro slide ${i + 1}');
      if (i < 2) await tapText(tester, 'Next');
    }
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db, height: 4000);
    await skipIntro(tester);
    for (var step = 1; step <= 5; step++) {
      checkPageText(tester, 'setup step $step');
      await (step < 5
          ? tapSetupNext(tester)
          : tapText(tester, 'Start planning'));
    }
    checkPageText(tester, 'welcome');
  });

  testWidgets('dashboard, months, month detail and settings', (tester) async {
    await seed(tester);
    await pumpApp(tester, db, height: 4000);
    checkPageText(tester, 'dashboard');
    await goToTab(tester, 'Months');
    checkPageText(tester, 'months');
    await tester.tap(find.text('November 2026'));
    await settle(tester);
    checkPageText(tester, 'month detail');
    await openSettingsFromMonths(tester);
    checkPageText(tester, 'settings');
  });

  testWidgets('dashboard with no allowance yet', (tester) async {
    await tester.runAsync(
      () => SettingsRepository(db).save(BudgetSettings.defaults()),
    );
    await pumpApp(tester, db, height: 4000);
    checkPageText(tester, 'empty dashboard');
  });
}

/// Back to Months, then Settings from its gear.
Future<void> openSettingsFromMonths(WidgetTester tester) async {
  await tester.pageBack();
  await settle(tester);
  await openSettings(tester);
}

bool _isIcon(Element element) {
  var icon = false;
  var depth = 0;
  element.visitAncestorElements((a) {
    icon = a.widget is Icon;
    return !icon && ++depth < 4;
  });
  return icon;
}

/// The color painted behind [element]: the nearest opaque fill among its
/// ancestors, with any translucent fills above it blended on top.
Color? _backgroundOf(Element element) {
  final layers = <Color>[];
  element.visitAncestorElements((a) {
    final color = _fillOf(a.widget);
    if (color == null || color.a == 0) return true;
    layers.add(color);
    return color.a < 1;
  });
  if (layers.isEmpty || layers.last.a < 1) return null;
  return layers.reversed.reduce((below, above) => Color.alphaBlend(above, below));
}

Color? _fillOf(Widget w) => switch (w) {
  Material(type: MaterialType.transparency) => null,
  Material(:final color) => color,
  ColoredBox(:final color) => color,
  DecoratedBox(decoration: BoxDecoration(:final color)) => color,
  _ => null,
};

/// Calls [onText] for each run of text in [span] with its color, inheriting
/// the color from parent spans.
void _visitText(
  InlineSpan span,
  Color? inherited,
  void Function(String text, Color? color) onText,
) {
  final color = span.style?.color ?? inherited;
  if (span is TextSpan) {
    if (span.text != null) onText(span.text!, color);
    for (final child in span.children ?? const <InlineSpan>[]) {
      _visitText(child, color, onText);
    }
  }
}
