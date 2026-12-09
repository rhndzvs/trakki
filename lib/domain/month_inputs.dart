import 'budget_settings.dart';
import 'month_span.dart';

/// The editable values for one month. Money is centavos.
class MonthInputs {
  const MonthInputs({
    required this.dailyRate,
    required this.internshipDays,
    required this.onsiteDays,
    required this.savingsPct,
    required this.wantsPct,
    required this.familyPct,
  });

  /// A new month's starting values: settings defaults, weekdays as
  /// internship days, and no onsite days yet.
  factory MonthInputs.defaultsFor(MonthSpan span, BudgetSettings settings) =>
      MonthInputs(
        dailyRate: settings.defaultDailyRate,
        internshipDays: span.defaultInternshipDays,
        onsiteDays: 0,
        savingsPct: settings.defaultSavingsPct,
        wantsPct: settings.defaultWantsPct,
        familyPct: settings.defaultFamilyPct,
      );

  /// Null until the user sets a rate; treated as ₱0 in calculations.
  final int? dailyRate;
  final int internshipDays;
  final int onsiteDays;
  final double savingsPct;
  final double wantsPct;
  final double familyPct;

  MonthInputs copyWith({
    int? Function()? dailyRate,
    int? internshipDays,
    int? onsiteDays,
    double? savingsPct,
    double? wantsPct,
    double? familyPct,
  }) => MonthInputs(
    dailyRate: dailyRate != null ? dailyRate() : this.dailyRate,
    internshipDays: internshipDays ?? this.internshipDays,
    onsiteDays: onsiteDays ?? this.onsiteDays,
    savingsPct: savingsPct ?? this.savingsPct,
    wantsPct: wantsPct ?? this.wantsPct,
    familyPct: familyPct ?? this.familyPct,
  );

  @override
  bool operator ==(Object other) =>
      other is MonthInputs &&
      other.dailyRate == dailyRate &&
      other.internshipDays == internshipDays &&
      other.onsiteDays == onsiteDays &&
      other.savingsPct == savingsPct &&
      other.wantsPct == wantsPct &&
      other.familyPct == familyPct;

  @override
  int get hashCode => Object.hash(
    dailyRate,
    internshipDays,
    onsiteDays,
    savingsPct,
    wantsPct,
    familyPct,
  );
}
