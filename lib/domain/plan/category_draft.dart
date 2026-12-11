import 'category.dart';
import 'month_ref.dart';
import 'percentages.dart';
import 'sync_record.dart';

/// Why a single category can't be saved yet.
enum CategoryProblem {
  nameEmpty,
  nameTooLong,

  /// A savings or percentage category without a percentage.
  percentMissing,
  percentOutOfRange,

  /// A fixed category without an amount ("Enter an amount").
  amountMissing,

  /// A per-day category without a daily rate ("Set a daily rate").
  rateMissing,

  /// A per-day category without a monthly cap ("Set a monthly cap").
  capMissing,
  negativeAmount,
}

/// Why a plan's set of categories can't be saved.
enum CategoryListProblem {
  /// Fewer than [minCategories] active categories.
  tooFew,

  /// More than [maxCategories] active categories.
  tooMany,

  /// Not exactly one savings category.
  savingsCount,
  duplicateName,
  duplicateColor,
}

const minCategories = 2;
const maxCategories = 8;
const maxCategoryNameLength = 24;

/// A category as typed in setup or the editor, or as a preset gives it.
/// Values may be missing until the user fills them in; [toRule] is null
/// until every required value is there.
class CategoryDraft {
  const CategoryDraft({
    required this.name,
    required this.kind,
    required this.colorKey,
    required this.iconKey,
    this.defaultPct,
    this.defaultAmount,
    this.ratePerDay,
    this.monthlyCap,
  });

  final String name;
  final CategoryKind kind;
  final String colorKey;
  final String iconKey;

  /// Hundredths of a percent, for savings and percentage categories.
  final int? defaultPct;

  /// Centavos, for fixed categories.
  final int? defaultAmount;

  /// Centavos, for per-day categories.
  final int? ratePerDay;
  final int? monthlyCap;

  List<CategoryProblem> get problems {
    final trimmed = name.trim();
    final amounts = [defaultAmount, ratePerDay, monthlyCap];
    return [
      if (trimmed.isEmpty) CategoryProblem.nameEmpty,
      if (trimmed.runes.length > maxCategoryNameLength)
        CategoryProblem.nameTooLong,
      if (kind.usesPercent && defaultPct == null)
        CategoryProblem.percentMissing,
      if (kind.usesPercent &&
          defaultPct != null &&
          !isPercentInRange(defaultPct!))
        CategoryProblem.percentOutOfRange,
      if (kind == CategoryKind.fixedAmount && defaultAmount == null)
        CategoryProblem.amountMissing,
      if (kind == CategoryKind.perDay && ratePerDay == null)
        CategoryProblem.rateMissing,
      if (kind == CategoryKind.perDay && monthlyCap == null)
        CategoryProblem.capMissing,
      if (amounts.any((a) => a != null && a < 0))
        CategoryProblem.negativeAmount,
    ];
  }

  /// The rule this draft describes, or null while it has problems.
  CategoryRule? toRule() {
    if (problems.isNotEmpty) return null;
    return switch (kind) {
      CategoryKind.savings => SavingsRule(defaultPct: defaultPct!),
      CategoryKind.percent => PercentRule(defaultPct: defaultPct!),
      CategoryKind.fixedAmount => FixedAmountRule(
        defaultAmount: defaultAmount!,
      ),
      CategoryKind.perDay => PerDayRule(
        ratePerDay: ratePerDay!,
        monthlyCap: monthlyCap!,
      ),
    };
  }

  CategorySummary get summary => (name: name, colorKey: colorKey, kind: kind);

  CategoryDraft copyWith({
    String? name,
    String? colorKey,
    String? iconKey,
    int? Function()? defaultPct,
    int? Function()? defaultAmount,
    int? Function()? ratePerDay,
    int? Function()? monthlyCap,
  }) => CategoryDraft(
    name: name ?? this.name,
    kind: kind,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
    defaultPct: defaultPct != null ? defaultPct() : this.defaultPct,
    defaultAmount: defaultAmount != null ? defaultAmount() : this.defaultAmount,
    ratePerDay: ratePerDay != null ? ratePerDay() : this.ratePerDay,
    monthlyCap: monthlyCap != null ? monthlyCap() : this.monthlyCap,
  );
}

/// What the list-level checks need to know about a category.
typedef CategorySummary = ({String name, String colorKey, CategoryKind kind});

extension CategorySummaryOf on Category {
  CategorySummary get summary => (name: name, colorKey: colorKey, kind: kind);

  /// This category as a draft, so a stored category is checked by exactly
  /// the same rules as a new one.
  CategoryDraft toDraft() => CategoryDraft(
    name: name,
    kind: kind,
    colorKey: colorKey,
    iconKey: iconKey,
    defaultPct: switch (rule) {
      SavingsRule(:final defaultPct) ||
      PercentRule(:final defaultPct) => defaultPct,
      _ => null,
    },
    defaultAmount: switch (rule) {
      FixedAmountRule(:final defaultAmount) => defaultAmount,
      _ => null,
    },
    ratePerDay: switch (rule) {
      PerDayRule(:final ratePerDay) => ratePerDay,
      _ => null,
    },
    monthlyCap: switch (rule) {
      PerDayRule(:final monthlyCap) => monthlyCap,
      _ => null,
    },
  );
}

/// Checks a plan's active categories together: 2 to 8 of them, exactly one
/// savings, and no two sharing a name (trimmed, any case) or a color.
List<CategoryListProblem> validateCategoryList(List<CategorySummary> active) {
  final names = active.map((c) => c.name.trim().toLowerCase()).toList();
  final colors = active.map((c) => c.colorKey).toList();
  return [
    if (active.length < minCategories) CategoryListProblem.tooFew,
    if (active.length > maxCategories) CategoryListProblem.tooMany,
    if (active.where((c) => c.kind == CategoryKind.savings).length != 1)
      CategoryListProblem.savingsCount,
    if (names.toSet().length != names.length) CategoryListProblem.duplicateName,
    if (colors.toSet().length != colors.length)
      CategoryListProblem.duplicateColor,
  ];
}

/// Categories that count toward the limit in [current]: not deleted and not
/// yet archived. A category archived from next month still counts this
/// month, so a month never has more than [maxCategories].
List<Category> activeCategories(Iterable<Category> all, MonthRef current) => [
  for (final c in all)
    if (!c.isDeleted && (c.archivedFrom == null || c.archivedFrom! > current))
      c,
]..sort((a, b) => a.position.compareTo(b.position));
