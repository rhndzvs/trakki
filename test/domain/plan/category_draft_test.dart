import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

CategoryDraft draft(
  CategoryKind kind, {
  String name = 'Food',
  String color = 'lime',
  int? pct,
  int? amount,
  int? rate,
  int? cap,
}) => CategoryDraft(
  name: name,
  kind: kind,
  colorKey: color,
  iconKey: 'food',
  defaultPct: pct,
  defaultAmount: amount,
  ratePerDay: rate,
  monthlyCap: cap,
);

Category stored(
  String id, {
  int position = 0,
  MonthRef? archivedFrom,
  int? deletedAt,
}) => Category(
  id: id,
  planId: 'p',
  name: id,
  colorKey: id,
  iconKey: 'food',
  position: position,
  rule: const PercentRule(defaultPct: 1000),
  archivedFrom: archivedFrom,
  createdAt: 0,
  updatedAt: 0,
  deletedAt: deletedAt,
);

void main() {
  group('a single category', () {
    test('needs a name of 1 to 24 characters after trimming', () {
      expect(draft(CategoryKind.percent, name: '   ', pct: 1).problems, [
        CategoryProblem.nameEmpty,
      ]);
      expect(
        draft(CategoryKind.percent, name: 'x' * 24, pct: 1).problems,
        isEmpty,
      );
      expect(draft(CategoryKind.percent, name: 'x' * 25, pct: 1).problems, [
        CategoryProblem.nameTooLong,
      ]);
      expect(
        draft(CategoryKind.percent, name: '  Food  ', pct: 1).problems,
        isEmpty,
      );
    });

    test('savings and percentage categories need a percentage of 0 to 100', () {
      expect(draft(CategoryKind.savings).problems, [
        CategoryProblem.percentMissing,
      ]);
      expect(draft(CategoryKind.percent, pct: 10001).problems, [
        CategoryProblem.percentOutOfRange,
      ]);
      expect(draft(CategoryKind.percent, pct: -1).problems, [
        CategoryProblem.percentOutOfRange,
      ]);
      expect(
        draft(CategoryKind.percent, pct: 0).toRule(),
        const PercentRule(defaultPct: 0),
      );
      expect(
        draft(CategoryKind.savings, pct: 10000).toRule(),
        const SavingsRule(defaultPct: 10000),
      );
    });

    test('a fixed category needs an amount ("Enter an amount")', () {
      expect(draft(CategoryKind.fixedAmount).problems, [
        CategoryProblem.amountMissing,
      ]);
      expect(
        draft(CategoryKind.fixedAmount, amount: 0).toRule(),
        const FixedAmountRule(defaultAmount: 0),
      );
    });

    test('a per-day category needs both a daily rate and a monthly cap', () {
      expect(draft(CategoryKind.perDay).problems, [
        CategoryProblem.rateMissing,
        CategoryProblem.capMissing,
      ]);
      expect(draft(CategoryKind.perDay, rate: 100).problems, [
        CategoryProblem.capMissing,
      ]);
      expect(draft(CategoryKind.perDay, cap: 100).problems, [
        CategoryProblem.rateMissing,
      ]);
      expect(
        draft(CategoryKind.perDay, rate: 100, cap: 0).toRule(),
        const PerDayRule(ratePerDay: 100, monthlyCap: 0),
      );
    });

    test('negative amounts are rejected', () {
      expect(draft(CategoryKind.perDay, rate: -1, cap: 5).problems, [
        CategoryProblem.negativeAmount,
      ]);
      expect(draft(CategoryKind.fixedAmount, amount: -1).problems, [
        CategoryProblem.negativeAmount,
      ]);
    });

    test('no rule while anything is missing', () {
      expect(draft(CategoryKind.fixedAmount).toRule(), isNull);
    });
  });

  group('a plan\'s category list', () {
    CategorySummary s(
      String name,
      String color, [
      CategoryKind kind = CategoryKind.percent,
    ]) => (name: name, colorKey: color, kind: kind);
    final savings = s('Savings', 'emerald', CategoryKind.savings);

    test('needs 2 to 8 categories', () {
      expect(validateCategoryList([savings]), [CategoryListProblem.tooFew]);
      expect(validateCategoryList([savings, s('A', 'sky')]), isEmpty);
      final nine = [savings, for (var i = 0; i < 8; i++) s('C$i', 'c$i')];
      expect(validateCategoryList(nine), [CategoryListProblem.tooMany]);
      expect(validateCategoryList(nine.take(8).toList()), isEmpty);
    });

    test('needs exactly one savings category', () {
      expect(validateCategoryList([s('A', 'sky'), s('B', 'teal')]), [
        CategoryListProblem.savingsCount,
      ]);
      expect(
        validateCategoryList([
          savings,
          s('Extra', 'teal', CategoryKind.savings),
        ]),
        [CategoryListProblem.savingsCount],
      );
    });

    test('names are unique ignoring case and spaces; colors are unique', () {
      expect(
        validateCategoryList([savings, s('Food', 'sky'), s(' food ', 'teal')]),
        [CategoryListProblem.duplicateName],
      );
      expect(
        validateCategoryList([savings, s('Food', 'sky'), s('Fun', 'sky')]),
        [CategoryListProblem.duplicateColor],
      );
    });
  });

  group('active categories', () {
    const nov = MonthRef(2026, 11);

    test(
      'leave out deleted ones and ones already archived, in position order',
      () {
        final active = activeCategories([
          stored('b', position: 1),
          stored('a', position: 0),
          stored('gone', deletedAt: 5),
          stored('archived', archivedFrom: nov),
          stored(
            'leaving',
            position: 2,
            archivedFrom: const MonthRef(2026, 12),
          ),
        ], nov);
        // Archived from next month: still counts toward the limit this month.
        expect(active.map((c) => c.id), ['a', 'b', 'leaving']);
      },
    );

    test('a category is part of new months before its archive month only', () {
      final c = stored('x', archivedFrom: nov);
      expect(c.isActiveIn(const MonthRef(2026, 10)), isTrue);
      expect(c.isActiveIn(nov), isFalse);
      expect(stored('y', deletedAt: 1).isActiveIn(nov), isFalse);
    });
  });
}
