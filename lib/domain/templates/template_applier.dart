import 'starter_template.dart';

abstract interface class TemplateApplier {
  /// Creates the template's categories and their allocations for
  /// [firstPeriodKey]. All or nothing: on any error, nothing is saved.
  /// Does not create income sources or finish onboarding.
  Future<void> apply(StarterTemplate template, String firstPeriodKey);
}
