import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/core/money/money_formatter.dart';
import 'package:trakki/domain/calculators/category_status_calculator.dart';
import 'package:trakki/domain/calculators/period_summary.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_progress_bar.dart';
import 'package:trakki/shared/widgets/display/category_tile.dart';

import '../widget_harness.dart';

Category _category({
  String name = 'Wants',
  CategoryKind kind = CategoryKind.spending,
}) => Category(
  id: 'c1',
  name: name,
  kind: kind,
  iconKey: 'shoppingBag',
  colorKey: 'lilac',
  sortOrder: 0,
  archived: false,
);

CategoryLine _line({
  CategoryKind kind = CategoryKind.spending,
  String name = 'Wants',
  int allocated = 280000,
  int? target,
  int actual = 0,
  int? remaining,
  CategoryStatus status = CategoryStatus.ok,
  int? progress,
  bool hasAllocation = true,
}) {
  final base = target ?? allocated;
  return CategoryLine(
    category: _category(name: name, kind: kind),
    allocated: Money(allocated),
    target: target == null ? null : Money(target),
    actual: Money(actual),
    remaining: Money(remaining ?? base - actual),
    status: status,
    progressBasisPoints: progress,
    hasAllocation: hasAllocation,
  );
}

void main() {
  const formatter = MoneyFormatter();

  group('status text (DESIGN.md section 11)', () {
    String label(CategoryLine line) =>
        CategoryTile.statusLabel(line, formatter);

    test('spending states', () {
      expect(label(_line(actual: 100000)), 'On track');
      expect(
        label(
          _line(
            actual: 252000,
            status: CategoryStatus.nearLimit,
            progress: 9000,
          ),
        ),
        '90% used',
      );
      expect(
        label(_line(actual: 280000, status: CategoryStatus.atLimit)),
        'Used all of it',
      );
      expect(
        label(_line(actual: 312000, status: CategoryStatus.over)),
        'Over by ₱320.00',
      );
    });

    test('savings states', () {
      expect(
        label(
          _line(
            kind: CategoryKind.savings,
            target: 524000,
            actual: 404000,
            status: CategoryStatus.inProgress,
          ),
        ),
        '₱1,200.00 to go',
      );
      expect(
        label(
          _line(
            kind: CategoryKind.savings,
            target: 524000,
            actual: 600000,
            status: CategoryStatus.inProgress,
          ),
        ),
        'Target reached',
      );
      expect(
        label(
          _line(
            kind: CategoryKind.savings,
            target: 524000,
            actual: 474000,
            status: CategoryStatus.behindTarget,
          ),
        ),
        'Behind target by ₱500.00',
      );
      expect(
        label(
          _line(
            kind: CategoryKind.savings,
            target: 524000,
            actual: 524000,
            status: CategoryStatus.onTarget,
          ),
        ),
        'Target reached',
      );
    });
  });

  testWidgets('shows icon, name, status, progress, and the three amounts', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      CategoryTile(
        line: _line(
          actual: 252000,
          status: CategoryStatus.nearLimit,
          progress: 9000,
        ),
      ),
    );

    expect(find.byIcon(AppIcons.shoppingBag), findsOneWidget);
    expect(find.text('Wants'), findsOneWidget);
    expect(find.text('90% used'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsOneWidget);
    expect(find.text('Allocated'), findsOneWidget);
    expect(find.text('₱2,800.00'), findsOneWidget);
    expect(find.text('Spent'), findsOneWidget);
    expect(find.text('₱2,520.00'), findsOneWidget);
    expect(find.text('Left'), findsOneWidget);
    expect(find.text('₱280.00'), findsOneWidget);
  });

  testWidgets('savings uses Target, Saved, and To go', (tester) async {
    await pumpInApp(
      tester,
      CategoryTile(
        line: _line(
          kind: CategoryKind.savings,
          allocated: 420000,
          target: 524000,
          status: CategoryStatus.inProgress,
        ),
      ),
    );

    expect(find.text('Target'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('To go'), findsOneWidget);
    expect(find.text('₱5,240.00 to go'), findsOneWidget);
  });

  testWidgets('no allocation and nothing spent reads "Not set"', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      CategoryTile(line: _line(allocated: 0, hasAllocation: false)),
    );

    expect(find.text('Not set'), findsOneWidget);
    expect(find.text('On track'), findsNothing);
    expect(find.text('₱0.00'), findsNWidgets(3));
  });

  testWidgets('long names and huge amounts do not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpInApp(
      tester,
      CategoryTile(
        line: _line(
          name: 'A very long category name that goes on and on ' * 3,
          allocated: 99999999999999,
          actual: 99999999999999,
          status: CategoryStatus.atLimit,
          progress: 10000,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('onTap makes it tappable', (tester) async {
    var taps = 0;
    await pumpInApp(tester, CategoryTile(line: _line(), onTap: () => taps++));

    await tester.tap(find.text('Wants'));
    expect(taps, 1);
  });
}
