import '../input_parsing.dart';
import 'category.dart';
import 'category_draft.dart';
import 'percentages.dart';
import 'plan.dart';
import 'plan_draft.dart';

/// A plan's settings as the user typed them, before parsing. Shared by the
/// Settings form and the step-by-step setup, so both accept exactly the
/// same input.
///
/// [categories] are the plan's categories in order. Their typed values are
/// keyed by index: [percents] for savings and percentage categories,
/// [rates] and [caps] for per-day ones. Each group check matches one setup
/// step; [toCategories] needs them all.
class PlanSettingsInput {
  const PlanSettingsInput({
    required this.start,
    required this.end,
    required this.dailyRate,
    required this.categories,
    this.percents = const {},
    this.rates = const {},
    this.caps = const {},
  });

  final DateTime start;
  final DateTime end;
  final String dailyRate;
  final List<CategoryDraft> categories;
  final Map<int, String> percents;
  final Map<int, String> rates;
  final Map<int, String> caps;

  /// Daily rate is optional: empty is fine, anything else must parse.
  static ParseResult<int?> parseOptionalMoney(String text) {
    if (text.trim().isEmpty) return const ParseResult.ok(null);
    final r = parseMoney(text);
    return r.isOk ? ParseResult.ok(r.value) : ParseResult.fail(r.error!);
  }

  bool get datesOk => !end.isBefore(start);

  bool get dailyRateOk => parseOptionalMoney(dailyRate).isOk;

  Iterable<int> _indexesOf(bool Function(CategoryKind kind) test) => [
    for (var i = 0; i < categories.length; i++)
      if (test(categories[i].kind)) i,
  ];

  /// Every per-day category has a valid rate and cap.
  bool get perDayOk => _indexesOf((k) => k == CategoryKind.perDay).every(
    (i) => parseMoney(rates[i] ?? '').isOk && parseMoney(caps[i] ?? '').isOk,
  );

  /// The percentages' total in hundredths, or null while any is invalid.
  int? get percentTotal {
    var total = 0;
    for (final i in _indexesOf((k) => k.usesPercent)) {
      final r = parsePercentHundredths(percents[i] ?? '');
      if (!r.isOk) return null;
      total += r.value!;
    }
    return total;
  }

  /// Each percentage is valid and together they are 100% or less.
  bool get splitOk {
    final total = percentTotal;
    return total != null && total <= fullPercent;
  }

  bool get isValid => datesOk && dailyRateOk && perDayOk && splitOk;

  /// The categories with the typed values, or null while anything is
  /// invalid.
  List<CategoryDraft>? toCategories() {
    if (!isValid) return null;
    return [
      for (var i = 0; i < categories.length; i++)
        switch (categories[i].kind) {
          CategoryKind.savings ||
          CategoryKind.percent => categories[i].copyWith(
            defaultPct: () => parsePercentHundredths(percents[i]!).value,
          ),
          CategoryKind.perDay => categories[i].copyWith(
            ratePerDay: () => parseMoney(rates[i]!).value,
            monthlyCap: () => parseMoney(caps[i]!).value,
          ),
          CategoryKind.fixedAmount => categories[i],
        },
    ];
  }

  /// The default daily rate, or null when empty. Only valid input.
  int? get dailyRateValue => parseOptionalMoney(dailyRate).value;

  /// A new plan from these values, keeping [base]'s name and income mode
  /// (a preset's). Null while anything is invalid.
  PlanDraft? toPlanDraft(PlanDraft base) {
    final drafts = toCategories();
    if (drafts == null) return null;
    return PlanDraft(
      name: base.name,
      startDate: start,
      endDate: end,
      incomeMode: base.incomeMode,
      defaultMonthlyIncome: base.defaultMonthlyIncome,
      defaultDailyRate: dailyRateValue,
      categories: drafts,
    );
  }

  /// [plan] and [categories] (the ones these values were made from, in the
  /// same order) changed to these values. Null while anything is invalid.
  ({Plan plan, List<Category> categories})? applyTo(
    Plan plan,
    List<Category> categories,
  ) {
    final drafts = toCategories();
    if (drafts == null || drafts.length != categories.length) return null;
    return (
      plan: plan.copyWith(
        startDate: start,
        endDate: () => end,
        defaultDailyRate: () => dailyRateValue,
      ),
      categories: [
        for (var i = 0; i < categories.length; i++)
          categories[i].copyWith(rule: drafts[i].toRule()),
      ],
    );
  }
}
