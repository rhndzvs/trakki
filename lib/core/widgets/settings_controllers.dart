import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';

/// The editable values behind a settings form, plus the field validators.
/// Owned by the Settings form and by the step-by-step setup, so both read
/// and check the same fields the same way. Call [dispose] when done.
///
/// [categories] are the plan's categories in order; each savings or
/// percentage category gets a percentage field, each per-day category a
/// rate and a cap field, keyed by its index.
class SettingsControllers {
  SettingsControllers({
    required this.start,
    required this.end,
    required int? dailyRate,
    required this.categories,
  }) : dailyRate = _amount(dailyRate),
       percents = {
         for (var i = 0; i < categories.length; i++)
           if (categories[i].kind.usesPercent)
             i: _percent(categories[i].defaultPct),
       },
       rates = {
         for (var i = 0; i < categories.length; i++)
           if (categories[i].kind == CategoryKind.perDay)
             i: _amount(categories[i].ratePerDay),
       },
       caps = {
         for (var i = 0; i < categories.length; i++)
           if (categories[i].kind == CategoryKind.perDay)
             i: _amount(categories[i].monthlyCap),
       };

  /// The fields for a new plan, from a preset's starting point.
  factory SettingsControllers.forDraft(PlanDraft draft) => SettingsControllers(
    start: draft.startDate,
    end: draft.endDate ?? addMonths(draft.startDate, internPlanMonths),
    dailyRate: draft.defaultDailyRate,
    categories: draft.categories,
  );

  /// The fields for a saved plan and its [active] categories.
  factory SettingsControllers.forPlan(Plan plan, List<Category> active) =>
      SettingsControllers(
        start: plan.startDate,
        // Plans made in setup always have an end date for now.
        end: plan.endDate ?? addMonths(plan.startDate, internPlanMonths),
        dailyRate: plan.defaultDailyRate,
        categories: [for (final c in active) c.toDraft()],
      );

  DateTime start;
  DateTime end;
  final List<CategoryDraft> categories;
  final TextEditingController dailyRate;
  final Map<int, TextEditingController> percents;
  final Map<int, TextEditingController> rates;
  final Map<int, TextEditingController> caps;

  static TextEditingController _amount(int? centavos) => TextEditingController(
    text: centavos == null ? '' : Formatters.editableAmount(centavos),
  );

  static TextEditingController _percent(int? hundredths) =>
      TextEditingController(
        text: hundredths == null
            ? ''
            : Formatters.editablePercent(hundredths / 100),
      );

  static Map<int, String> _texts(Map<int, TextEditingController> c) => {
    for (final e in c.entries) e.key: e.value.text,
  };

  /// What is typed right now, ready for the domain checks.
  PlanSettingsInput get input => PlanSettingsInput(
    start: start,
    end: end,
    dailyRate: dailyRate.text,
    categories: categories,
    percents: _texts(percents),
    rates: _texts(rates),
    caps: _texts(caps),
  );

  static String? requiredMoney(String? text) {
    final r = parseMoney(text ?? '');
    return r.isOk ? null : ValidationMessages.money(r.error!);
  }

  static String? optionalMoney(String? text) {
    final r = PlanSettingsInput.parseOptionalMoney(text ?? '');
    return r.isOk ? null : ValidationMessages.money(r.error!);
  }

  void dispose() {
    for (final c in [
      dailyRate,
      ...percents.values,
      ...rates.values,
      ...caps.values,
    ]) {
      c.dispose();
    }
  }
}
