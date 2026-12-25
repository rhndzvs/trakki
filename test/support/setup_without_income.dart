import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trakki/core/utils/date_only.dart';
import 'package:trakki/data/providers.dart';
import 'package:trakki/domain/models/budget_period.dart';
import 'package:trakki/domain/templates/starter_template.dart';

/// Saves a finished setup that has no income source, with [template] in
/// today's period.
///
/// Setup now always asks for income, but phones set up before that, and
/// restored backups, can still have none, so the screens must handle it.
Future<void> setUpWithoutIncome(
  ProviderContainer container, {
  required StarterTemplate template,
  required int startDay,
}) => container.read(transactionRunnerProvider).run(() async {
  final settings = container.read(settingsRepositoryProvider);
  await settings.update(currencyCode: 'PHP', periodStartDay: startDay);
  final today = DateOnly.today(container.read(clockProvider));
  await container
      .read(templateApplierProvider)
      .apply(template, BudgetPeriod.containing(today, startDay).key);
  await settings.update(onboardingDone: true);
});
