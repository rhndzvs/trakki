import 'month_ref.dart';
import 'sync_record.dart';

/// How a category gets its budget. See the table in CLAUDE.md.
enum CategoryKind {
  /// The one Savings category: a percentage plus any remainder.
  savings,

  /// A percentage of what is left after fixed and per-day costs.
  percent,

  /// A set amount, taken off the top.
  fixedAmount,

  /// Its monthly cap, taken off the top; actual is days × rate.
  perDay;

  /// Whether the user records entries for it. Per-day actuals are computed.
  bool get isItemized => this != perDay;

  /// Whether its budget is a percentage of `distributable`.
  bool get usesPercent => this == savings || this == percent;
}

/// A category's budget settings. Each kind carries exactly the values it
/// needs, all required: a saved category is never missing one.
sealed class CategoryRule {
  const CategoryRule();

  CategoryKind get kind;
}

/// Percentages are integer hundredths (`3000` = 30%).
final class SavingsRule extends CategoryRule {
  const SavingsRule({required this.defaultPct});

  final int defaultPct;

  @override
  CategoryKind get kind => CategoryKind.savings;

  @override
  bool operator ==(Object other) =>
      other is SavingsRule && other.defaultPct == defaultPct;

  @override
  int get hashCode => Object.hash(kind, defaultPct);
}

final class PercentRule extends CategoryRule {
  const PercentRule({required this.defaultPct});

  final int defaultPct;

  @override
  CategoryKind get kind => CategoryKind.percent;

  @override
  bool operator ==(Object other) =>
      other is PercentRule && other.defaultPct == defaultPct;

  @override
  int get hashCode => Object.hash(kind, defaultPct);
}

/// [defaultAmount] is centavos; each month can change its own amount.
final class FixedAmountRule extends CategoryRule {
  const FixedAmountRule({required this.defaultAmount});

  final int defaultAmount;

  @override
  CategoryKind get kind => CategoryKind.fixedAmount;

  @override
  bool operator ==(Object other) =>
      other is FixedAmountRule && other.defaultAmount == defaultAmount;

  @override
  int get hashCode => Object.hash(kind, defaultAmount);
}

/// Rate and cap are centavos and apply to every month, like the original
/// commute settings. The cap is the budget.
final class PerDayRule extends CategoryRule {
  const PerDayRule({required this.ratePerDay, required this.monthlyCap});

  final int ratePerDay;
  final int monthlyCap;

  @override
  CategoryKind get kind => CategoryKind.perDay;

  @override
  bool operator ==(Object other) =>
      other is PerDayRule &&
      other.ratePerDay == ratePerDay &&
      other.monthlyCap == monthlyCap;

  @override
  int get hashCode => Object.hash(kind, ratePerDay, monthlyCap);
}

/// A stored, user-defined budget category.
class Category implements SyncRecord {
  const Category({
    required this.id,
    required this.planId,
    required this.name,
    required this.colorKey,
    required this.iconKey,
    required this.position,
    required this.rule,
    this.archivedFrom,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String planId;
  final String name;

  /// Palette and icon tokens from DESIGN.md, such as `sky` and `bus`.
  final String colorKey;
  final String iconKey;

  /// Order in lists, charts and the per-day clamp. Lower comes first.
  final int position;
  final CategoryRule rule;

  /// The first month it is no longer part of, or null while in use.
  final MonthRef? archivedFrom;

  @override
  final int createdAt;
  @override
  final int updatedAt;
  @override
  final int? deletedAt;

  CategoryKind get kind => rule.kind;

  /// Whether a month created now for [month] includes this category.
  bool isActiveIn(MonthRef month) =>
      !isDeleted && (archivedFrom == null || month < archivedFrom!);

  Category copyWith({
    String? name,
    String? colorKey,
    String? iconKey,
    int? position,
    CategoryRule? rule,
    MonthRef? Function()? archivedFrom,
    int? updatedAt,
    int? Function()? deletedAt,
  }) => Category(
    id: id,
    planId: planId,
    name: name ?? this.name,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
    position: position ?? this.position,
    rule: rule ?? this.rule,
    archivedFrom: archivedFrom != null ? archivedFrom() : this.archivedFrom,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}
