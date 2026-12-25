import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/repositories/local_allocation_repository.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/data/seed/local_template_applier.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/templates/starter_template.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/validators/input_validators.dart';
import 'package:uuid/uuid.dart';

import '../../support/intern_template.dart';
import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late LocalCategoryRepository categories;
  late LocalAllocationRepository allocations;
  late LocalTemplateApplier applier;

  setUp(() {
    db = openTestDatabase();
    final clock = FakeClock();
    categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    allocations = LocalAllocationRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    applier = LocalTemplateApplier(
      db,
      categories: categories,
      allocations: allocations,
    );
  });

  tearDown(() => db.close());

  /// Allocation for the category named [name] in [periodKey].
  Future<Allocation> allocationFor(String name, String periodKey) async {
    final cats = await categories.watchActive().first;
    final id = cats.singleWhere((c) => c.name == name).id;
    final list = await allocations.watchForPeriod(periodKey).first;
    return list.singleWhere((a) => a.categoryId == id);
  }

  test('Blank creates nothing', () async {
    await applier.apply(StarterTemplates.blank, '2026-11');

    expect(await categories.watchAll().first, isEmpty);
    expect(await allocations.watchForPeriod('2026-11').first, isEmpty);
  });

  test('50/30/20 creates Needs, Wants, Savings', () async {
    await applier.apply(StarterTemplates.fiftyThirtyTwenty, '2026-11');

    final cats = await categories.watchActive().first;
    expect(cats.map((c) => c.name), ['Needs', 'Wants', 'Savings']);
    expect(cats.map((c) => c.kind), [
      CategoryKind.spending,
      CategoryKind.spending,
      CategoryKind.savings,
    ]);
    expect(cats.map((c) => c.sortOrder), [0, 1, 2]);
    expect(cats.map((c) => c.iconKey), ['house', 'shoppingBag', 'piggyBank']);
    expect(cats.map((c) => c.colorKey), ['teal', 'lilac', 'pink']);

    final list = await allocations.watchForPeriod('2026-11').first;
    expect(list, hasLength(3));
    expect(list.every((a) => a.mode == AllocationMode.percent), isTrue);
    expect((await allocationFor('Needs', '2026-11')).value, 5000);
    expect((await allocationFor('Wants', '2026-11')).value, 3000);
    expect((await allocationFor('Savings', '2026-11')).value, 2000);
  });

  test('With family creates Needs, Family Support, Wants, Savings', () async {
    await applier.apply(StarterTemplates.withFamily, '2026-11');

    final cats = await categories.watchActive().first;
    expect(cats.map((c) => c.name), [
      'Needs',
      'Family Support',
      'Wants',
      'Savings',
    ]);
    expect(cats.map((c) => c.kind), [
      CategoryKind.spending,
      CategoryKind.spending,
      CategoryKind.spending,
      CategoryKind.savings,
    ]);
    expect(cats.map((c) => c.sortOrder), [0, 1, 2, 3]);
    expect(cats.map((c) => c.iconKey), [
      'house',
      'heart',
      'shoppingBag',
      'piggyBank',
    ]);
    expect(cats.map((c) => c.colorKey), ['teal', 'peach', 'lilac', 'pink']);

    final list = await allocations.watchForPeriod('2026-11').first;
    expect(list, hasLength(4));
    expect(list.every((a) => a.mode == AllocationMode.percent), isTrue);
    expect((await allocationFor('Needs', '2026-11')).value, 5000);
    expect((await allocationFor('Family Support', '2026-11')).value, 2000);
    expect((await allocationFor('Wants', '2026-11')).value, 1500);
    expect((await allocationFor('Savings', '2026-11')).value, 1500);
  });

  group('the Intern reference template', () {
    setUp(() => applier.apply(internTemplate, '2026-11'));

    test('creates the four categories with DESIGN.md colors', () async {
      final cats = await categories.watchActive().first;
      expect(cats.map((c) => c.name), [
        'Commute',
        'Savings',
        'Wants',
        'Family Support',
      ]);
      expect(cats.map((c) => c.kind), [
        CategoryKind.rateQuantity,
        CategoryKind.savings,
        CategoryKind.spending,
        CategoryKind.spending,
      ]);
      expect(cats.map((c) => c.colorKey), ['sky', 'pink', 'lilac', 'peach']);
      expect(cats.map((c) => c.iconKey), [
        'bus',
        'piggyBank',
        'shoppingBag',
        'heart',
      ]);

      final commute = cats.first;
      expect(commute.unitRate, const Money(22000));
      expect(commute.unitLabel, 'onsite day');
      expect(cats.skip(1).every((c) => c.unitRate == null), isTrue);
    });

    test('creates the allocations for the first period only', () async {
      final commute = await allocationFor('Commute', '2026-11');
      expect(commute.mode, AllocationMode.fixed);
      expect(commute.fixedAmount, const Money(176000));
      expect(commute.units, isNull);
      // The first period's own commute rate (₱220 per onsite day).
      expect(commute.unitRate, const Money(22000));

      expect((await allocationFor('Savings', '2026-11')).basisPoints, 3000);
      expect((await allocationFor('Savings', '2026-11')).unitRate, isNull);
      expect((await allocationFor('Wants', '2026-11')).basisPoints, 2000);
      expect(
        (await allocationFor('Family Support', '2026-11')).basisPoints,
        3000,
      );
      expect(await allocations.watchForPeriod('2026-12').first, isEmpty);
    });

    test('matches the PRD 6.5 reference numbers for ₱14,000 income', () async {
      const income = Money(1400000); // 700 × 20 workdays
      final list = await allocations.watchForPeriod('2026-11').first;

      Money amountOf(Allocation a) => switch (a.mode) {
        AllocationMode.percent => income.percent(a.value),
        AllocationMode.fixed => Money(a.value),
      };

      expect(
        amountOf(await allocationFor('Commute', '2026-11')),
        const Money(176000),
      );
      expect(
        amountOf(await allocationFor('Savings', '2026-11')),
        const Money(420000),
      );
      expect(
        amountOf(await allocationFor('Wants', '2026-11')),
        const Money(280000),
      );
      expect(
        amountOf(await allocationFor('Family Support', '2026-11')),
        const Money(420000),
      );

      final allocated = list.map(amountOf).fold(Money.zero, (a, b) => a + b);
      expect(allocated, const Money(1296000));
      expect(income - allocated, const Money(104000));
      // Commute actual at 8 onsite days equals its allocation.
      expect(const Money(22000).times(8), const Money(176000));
    });
  });

  test('is all or nothing when a later step fails', () async {
    const broken = StarterTemplate(
      id: 'broken',
      name: 'Broken',
      categories: [
        TemplateCategory(
          name: 'Needs',
          kind: CategoryKind.spending,
          iconKey: 'house',
          colorKey: 'teal',
          allocationMode: AllocationMode.percent,
          allocationValue: 5000,
        ),
        TemplateCategory(
          name: 'Wants',
          kind: CategoryKind.spending,
          iconKey: 'shoppingBag',
          colorKey: 'lilac',
          allocationMode: AllocationMode.percent,
          allocationValue: 3000,
        ),
        TemplateCategory(
          name: 'Savings',
          kind: CategoryKind.savings,
          iconKey: 'piggyBank',
          colorKey: 'pink',
          allocationMode: AllocationMode.percent,
          allocationValue: 10001, // invalid: over 100%
        ),
      ],
    );

    await expectLater(
      () => applier.apply(broken, '2026-11'),
      throwsInputValidation(ValidationError.percentOutOfRange),
    );

    expect(await db.select(db.categoriesTable).get(), isEmpty);
    expect(await db.select(db.allocationsTable).get(), isEmpty);
  });
}
