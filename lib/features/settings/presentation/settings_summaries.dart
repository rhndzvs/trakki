import '../../../core/formatters/formatters.dart';
import '../../../core/widgets/settings_topic.dart';
import '../../../domain/domain.dart';

/// The short current value shown under each Settings row.
abstract final class SettingsSummaries {
  static String of(SettingsTopic topic, BudgetSettings s) => switch (topic) {
    SettingsTopic.dates => Formatters.dateRange(
      s.internshipStart,
      s.internshipEnd,
    ),
    SettingsTopic.dailyRate =>
      s.defaultDailyRate == null
          ? 'Not set yet'
          : '${Formatters.currency(s.defaultDailyRate!)} for new months',
    SettingsTopic.commute =>
      '${Formatters.currency(s.commuteRatePerDay)} a day, up to '
          '${Formatters.currency(s.maxMonthlyCommuteBudget)} a month',
    SettingsTopic.split =>
      'Savings ${Formatters.percent(s.defaultSavingsPct)} · '
          'Wants ${Formatters.percent(s.defaultWantsPct)} · '
          'Family ${Formatters.percent(s.defaultFamilyPct)}',
  };
}
