import '../calendar.dart';
import 'income_mode.dart';
import 'month_ref.dart';
import 'sync_record.dart';

/// A person's budget setup. Money is centavos.
class Plan implements SyncRecord {
  Plan({
    required this.id,
    required this.name,
    required DateTime startDate,
    DateTime? endDate,
    required this.incomeMode,
    this.defaultMonthlyIncome,
    this.defaultDailyRate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  }) : startDate = dateOnly(startDate),
       endDate = endDate == null ? null : dateOnly(endDate);

  @override
  final String id;
  final String name;
  final DateTime startDate;

  /// Null for a plan that continues indefinitely.
  final DateTime? endDate;

  /// The mode new months start with.
  final IncomeMode incomeMode;

  /// Starting values for new months. Null until the user sets them.
  final int? defaultMonthlyIncome;
  final int? defaultDailyRate;

  @override
  final int createdAt;
  @override
  final int updatedAt;
  @override
  final int? deletedAt;

  MonthRef get startMonth => MonthRef.of(startDate);
  MonthRef? get endMonth => endDate == null ? null : MonthRef.of(endDate!);

  Plan copyWith({
    String? name,
    DateTime? startDate,
    DateTime? Function()? endDate,
    IncomeMode? incomeMode,
    int? Function()? defaultMonthlyIncome,
    int? Function()? defaultDailyRate,
    int? updatedAt,
    int? Function()? deletedAt,
  }) => Plan(
    id: id,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate != null ? endDate() : this.endDate,
    incomeMode: incomeMode ?? this.incomeMode,
    defaultMonthlyIncome: defaultMonthlyIncome != null
        ? defaultMonthlyIncome()
        : this.defaultMonthlyIncome,
    defaultDailyRate: defaultDailyRate != null
        ? defaultDailyRate()
        : this.defaultDailyRate,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}
