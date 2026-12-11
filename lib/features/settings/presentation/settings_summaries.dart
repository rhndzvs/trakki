import '../../../core/formatters/formatters.dart';
import '../../../core/widgets/settings_topic.dart';
import '../../../domain/plan/plan_domain.dart';

/// The short current value shown under each Settings row. [categories] are
/// the plan's active categories, in order.
abstract final class SettingsSummaries {
  static String of(SettingsTopic topic, Plan plan, List<Category> categories) =>
      switch (topic) {
        SettingsTopic.dates =>
          plan.endDate == null
              ? 'From ${Formatters.date(plan.startDate)}'
              : Formatters.dateRange(plan.startDate, plan.endDate!),
        SettingsTopic.dailyRate =>
          plan.defaultDailyRate == null
              ? 'Not set yet'
              : '${Formatters.currency(plan.defaultDailyRate!)} for new months',
        SettingsTopic.commute => [
          for (final c in categories)
            if (c.rule case PerDayRule(:final ratePerDay, :final monthlyCap))
              '${Formatters.currency(ratePerDay)} a day, up to '
                  '${Formatters.currency(monthlyCap)} a month',
        ].join(' · '),
        SettingsTopic.split => [
          for (final c in categories)
            if (c.rule
                case SavingsRule(:final defaultPct) ||
                    PercentRule(:final defaultPct))
              '${c.name} ${Formatters.percent(defaultPct / 100)}',
        ].join(' · '),
      };
}
