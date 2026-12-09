import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';
import 'package:trakki/features/dashboard/presentation/chart_descriptions.dart';

void main() {
  final settings = BudgetSettings.defaults();
  MonthView view(int id, int month, int year, List<Entry> entries) =>
      buildMonthView(
        MonthRecord(
          id: id,
          year: year,
          month: month,
          inputs: const MonthInputs(
            dailyRate: 50000,
            internshipDays: 20,
            onsiteDays: 2,
            savingsPct: 30,
            wantsPct: 20,
            familyPct: 30,
          ),
        ),
        settings,
        entries,
      );

  final s = summarizeMonths([
    view(1, 11, 2026, [
      Entry(
        category: BudgetCategory.savings,
        date: DateTime(2026, 11, 5),
        note: '',
        amount: 100000,
      ),
    ]),
    view(2, 12, 2026, const []),
  ]);

  test('allowance lists each month', () {
    expect(
      ChartDescriptions.allowance(s),
      'Bar chart of monthly allowance. Nov: ₱10,000.00. Dec: ₱10,000.00.',
    );
  });

  test('expenses list each category per month', () {
    expect(
      ChartDescriptions.expenses(s),
      startsWith(
        'Stacked bar chart of monthly expenses by category. Nov: Commute '
        '₱440.00, Wants ₱0.00, Family Support ₱0.00.',
      ),
    );
  });

  test('savings states progress against the goal', () {
    expect(
      ChartDescriptions.savings(s),
      startsWith(
        'Line chart of savings over the internship. By Dec: saved ₱1,000.00 '
        'of a ₱8,240.00 goal.',
      ),
    );
  });

  test('budget vs actual names every category', () {
    final text = ChartDescriptions.budgetVsActual(s);
    for (final c in BudgetCategory.values) {
      expect(text, contains('${c.label}: budget'));
    }
  });
}
