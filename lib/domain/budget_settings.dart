import 'calendar.dart';
import 'money.dart';

/// App-wide settings and the defaults new months start from.
/// Money values are centavos.
class BudgetSettings {
  BudgetSettings({
    required DateTime internshipStart,
    required DateTime internshipEnd,
    this.commuteRatePerDay = defaultCommuteRatePerDay,
    this.maxMonthlyCommuteBudget = defaultMaxMonthlyCommuteBudget,
    this.defaultDailyRate,
    this.defaultSavingsPct = 30,
    this.defaultWantsPct = 20,
    this.defaultFamilyPct = 30,
  }) : internshipStart = dateOnly(internshipStart),
       internshipEnd = dateOnly(internshipEnd);

  /// The defaults from CLAUDE.md.
  factory BudgetSettings.defaults() => BudgetSettings(
    internshipStart: DateTime.utc(2026, 11, 3),
    internshipEnd: DateTime.utc(2027, 5, 3),
  );

  static const defaultCommuteRatePerDay = 22000; // ₱220
  static const defaultMaxMonthlyCommuteBudget = 176000; // ₱1,760

  final DateTime internshipStart;
  final DateTime internshipEnd;
  final int commuteRatePerDay;
  final int maxMonthlyCommuteBudget;

  /// Empty until the user sets it.
  final int? defaultDailyRate;
  final double defaultSavingsPct;
  final double defaultWantsPct;
  final double defaultFamilyPct;

  BudgetSettings copyWith({
    DateTime? internshipStart,
    DateTime? internshipEnd,
    int? commuteRatePerDay,
    int? maxMonthlyCommuteBudget,
    int? Function()? defaultDailyRate,
    double? defaultSavingsPct,
    double? defaultWantsPct,
    double? defaultFamilyPct,
  }) => BudgetSettings(
    internshipStart: internshipStart ?? this.internshipStart,
    internshipEnd: internshipEnd ?? this.internshipEnd,
    commuteRatePerDay: commuteRatePerDay ?? this.commuteRatePerDay,
    maxMonthlyCommuteBudget:
        maxMonthlyCommuteBudget ?? this.maxMonthlyCommuteBudget,
    defaultDailyRate: defaultDailyRate != null
        ? defaultDailyRate()
        : this.defaultDailyRate,
    defaultSavingsPct: defaultSavingsPct ?? this.defaultSavingsPct,
    defaultWantsPct: defaultWantsPct ?? this.defaultWantsPct,
    defaultFamilyPct: defaultFamilyPct ?? this.defaultFamilyPct,
  );

  /// Problems that should stop the settings from being saved.
  List<SettingsError> validate() => [
    if (internshipEnd.isBefore(internshipStart)) SettingsError.endBeforeStart,
    if (commuteRatePerDay < 0 ||
        maxMonthlyCommuteBudget < 0 ||
        (defaultDailyRate ?? 0) < 0)
      SettingsError.negativeAmount,
    if ([
      defaultSavingsPct,
      defaultWantsPct,
      defaultFamilyPct,
    ].any((p) => p < 0 || p > 100))
      SettingsError.percentOutOfRange,
    if (percentToBasisPoints(defaultSavingsPct) +
            percentToBasisPoints(defaultWantsPct) +
            percentToBasisPoints(defaultFamilyPct) >
        10000)
      SettingsError.overAllocated,
  ];
}

enum SettingsError {
  endBeforeStart,
  negativeAmount,
  percentOutOfRange,
  overAllocated,
}
