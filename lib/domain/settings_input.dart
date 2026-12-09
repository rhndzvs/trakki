import 'budget_settings.dart';
import 'input_parsing.dart';
import 'money.dart';

/// Settings as the user typed them, before parsing. Shared by the Settings
/// form and the step-by-step setup, so both accept exactly the same input.
///
/// Each group check matches one setup step; [toSettings] needs them all.
class SettingsInput {
  const SettingsInput({
    required this.start,
    required this.end,
    required this.dailyRate,
    required this.commuteRate,
    required this.maxCommute,
    required this.savings,
    required this.wants,
    required this.family,
  });

  final DateTime start;
  final DateTime end;
  final String dailyRate;
  final String commuteRate;
  final String maxCommute;
  final String savings;
  final String wants;
  final String family;

  /// Daily rate is optional: empty is fine, anything else must parse.
  static ParseResult<int?> parseOptionalMoney(String text) {
    if (text.trim().isEmpty) return const ParseResult.ok(null);
    final r = parseMoney(text);
    return r.isOk ? ParseResult.ok(r.value) : ParseResult.fail(r.error!);
  }

  bool get datesOk => !end.isBefore(start);

  bool get dailyRateOk => parseOptionalMoney(dailyRate).isOk;

  bool get commuteOk =>
      parseMoney(commuteRate).isOk && parseMoney(maxCommute).isOk;

  /// Each percentage is valid and together they are 100% or less.
  bool get splitOk {
    final pct = [savings, wants, family].map(parsePercent).toList();
    if (pct.any((r) => !r.isOk)) return false;
    return !isOverAllocated(pct[0].value!, pct[1].value!, pct[2].value!);
  }

  /// The settings these values describe, or null if anything is invalid.
  BudgetSettings? toSettings() {
    if (!datesOk || !dailyRateOk || !commuteOk || !splitOk) return null;
    final settings = BudgetSettings(
      internshipStart: start,
      internshipEnd: end,
      commuteRatePerDay: parseMoney(commuteRate).value!,
      maxMonthlyCommuteBudget: parseMoney(maxCommute).value!,
      defaultDailyRate: parseOptionalMoney(dailyRate).value,
      defaultSavingsPct: parsePercent(savings).value!,
      defaultWantsPct: parsePercent(wants).value!,
      defaultFamilyPct: parsePercent(family).value!,
    );
    return settings.validate().isEmpty ? settings : null;
  }
}
