import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

import '../helpers/legacy_inputs.dart';
import 'legacy_calculator.dart';

/// Runs the frozen internship-only calculator and the new engine on the
/// same month (as an Intern-preset plan) and returns what differs, or an
/// empty list when the two agree on every figure.
List<String> differences(LegacyInputs inputs, List<LegacyEntry> entries) {
  final old = legacyCalculate(inputs, entries);
  final intern = internFromLegacy(inputs, entries);
  final now = intern.plan.calc(intern.month, intern.entries);
  final diffs = <String>[];
  void check(String what, Object? a, Object? b) {
    if (a != b) diffs.add('$what: legacy $a, new $b');
  }

  check('income', old.monthlyAllowance, now.income);
  check('distributable', old.distributable, now.distributable);
  check('savings base', old.savingsBase, now.savingsBase);
  check('unallocated', old.unallocated, now.unallocated);
  check('left to spend', old.leftToSpend, now.leftToSpend);
  for (final c in LegacyCategory.values) {
    final a = old.categories[c]!;
    final b = now[intern.plan[legacyName(c)].id]!;
    check('${c.name} budget', a.budget, b.budget);
    check('${c.name} actual', a.actual, b.actual);
    check('${c.name} status', a.status.name, b.status.name);
  }

  String oldIssue(LegacyIssue i) {
    final type = i.type == LegacyIssueType.commuteOverBudget
        ? PlanIssueType.capExceeded.name
        : i.type.name;
    final name = i.category == null ? '-' : legacyName(i.category!);
    return '$type|$name|${i.amount}';
  }

  String newIssue(PlanIssue i) {
    final name = i.categoryId == null
        ? '-'
        : intern.plan.categories.firstWhere((c) => c.id == i.categoryId).name;
    return '${i.type.name}|$name|${i.amount}';
  }

  check(
    'issues',
    old.issues.map(oldIssue).join(', '),
    now.issues.map(newIssue).join(', '),
  );
  return diffs;
}

void main() {
  group('worked example 1 matches the internship-only calculator', () {
    const example = LegacyInputs(
      dailyRate: 50000,
      internshipDays: 20,
      onsiteDays: 8,
      savingsPct: 30,
      wantsPct: 20,
      familyPct: 30,
    );

    test('₱500 × 20 days, 30/20/30, 8 onsite days', () {
      expect(differences(example, const []), isEmpty);
    });

    test('9 onsite days (commute warning)', () {
      const nine = LegacyInputs(
        dailyRate: 50000,
        internshipDays: 20,
        onsiteDays: 9,
        savingsPct: 30,
        wantsPct: 20,
        familyPct: 30,
      );
      expect(differences(nine, const []), isEmpty);
    });

    test('50/30/30 (over-allocated)', () {
      const over = LegacyInputs(
        dailyRate: 50000,
        internshipDays: 20,
        onsiteDays: 8,
        savingsPct: 50,
        wantsPct: 30,
        familyPct: 30,
      );
      expect(differences(over, const []), isEmpty);
    });

    test('₱50 × 10 days (commute budget clamps to ₱500)', () {
      const small = LegacyInputs(
        dailyRate: 5000,
        internshipDays: 10,
        onsiteDays: 0,
        savingsPct: 30,
        wantsPct: 20,
        familyPct: 30,
      );
      expect(differences(small, const []), isEmpty);
    });

    test('no daily rate yet', () {
      const none = LegacyInputs(
        dailyRate: null,
        internshipDays: 20,
        onsiteDays: 3,
        savingsPct: 30,
        wantsPct: 20,
        familyPct: 30,
      );
      expect(differences(none, const []), isEmpty);
    });
  });

  test('400 random months give identical results', () {
    final random = Random(20261211);
    final seen = <String>{};
    final factors = [0.0, 0.5, 0.9, 0.92, 0.95, 1.0, 1.01, 1.5];

    for (var i = 0; i < 400; i++) {
      int pct() => random.nextInt(10001);
      final inputs = LegacyInputs(
        dailyRate: random.nextInt(10) == 0 ? null : random.nextInt(300001),
        internshipDays: random.nextInt(24),
        onsiteDays: random.nextInt(32),
        // Hundredths as the old app stored them: doubles with 2 decimals.
        savingsPct: pct() / 100,
        wantsPct: (random.nextBool() ? pct() ~/ 2 : pct()) / 100,
        familyPct: (random.nextBool() ? pct() ~/ 3 : pct()) / 100,
        commuteRatePerDay: random.nextInt(60001),
        maxMonthlyCommuteBudget: random.nextInt(400001),
      );

      // Spending around each budget, so near-limit and over-budget cases
      // come up often, split over 1 to 3 entries.
      final budgets = legacyCalculate(inputs).categories;
      final entries = <LegacyEntry>[];
      for (final c in [
        LegacyCategory.savings,
        LegacyCategory.wants,
        LegacyCategory.familySupport,
      ]) {
        final factor = factors[random.nextInt(factors.length)];
        var total = (budgets[c]!.budget * factor).round();
        final parts = 1 + random.nextInt(3);
        for (var p = 1; p < parts && total > 1; p++) {
          final piece = 1 + random.nextInt(total);
          entries.add(LegacyEntry(c, piece));
          total -= piece;
        }
        if (total > 0) entries.add(LegacyEntry(c, total));
      }

      final diffs = differences(inputs, entries);
      expect(diffs, isEmpty, reason: 'case $i: ${diffs.join('; ')}');
      for (final issue in legacyCalculate(inputs, entries).issues) {
        seen.add(issue.type.name);
      }
    }

    // The sample must exercise every rule, or it proves little.
    expect(seen, containsAll(LegacyIssueType.values.map((t) => t.name)));
  });
}
