import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../formatters/formatters.dart';
import '../messages/validation_messages.dart';

/// The editable values behind a settings form, plus the field validators.
/// Owned by the Settings form and by the step-by-step setup, so both read and
/// check the same fields the same way. Call [dispose] when done.
class SettingsControllers {
  SettingsControllers(BudgetSettings initial)
    : start = initial.internshipStart,
      end = initial.internshipEnd,
      dailyRate = _amount(initial.defaultDailyRate),
      commuteRate = _amount(initial.commuteRatePerDay),
      maxCommute = _amount(initial.maxMonthlyCommuteBudget),
      savings = _percent(initial.defaultSavingsPct),
      wants = _percent(initial.defaultWantsPct),
      family = _percent(initial.defaultFamilyPct);

  DateTime start;
  DateTime end;
  final TextEditingController dailyRate;
  final TextEditingController commuteRate;
  final TextEditingController maxCommute;
  final TextEditingController savings;
  final TextEditingController wants;
  final TextEditingController family;

  static TextEditingController _amount(int? centavos) => TextEditingController(
    text: centavos == null ? '' : Formatters.editableAmount(centavos),
  );

  static TextEditingController _percent(double value) =>
      TextEditingController(text: Formatters.editablePercent(value));

  /// What is typed right now, ready for the domain checks.
  SettingsInput get input => SettingsInput(
    start: start,
    end: end,
    dailyRate: dailyRate.text,
    commuteRate: commuteRate.text,
    maxCommute: maxCommute.text,
    savings: savings.text,
    wants: wants.text,
    family: family.text,
  );

  static String? requiredMoney(String? text) {
    final r = parseMoney(text ?? '');
    return r.isOk ? null : ValidationMessages.money(r.error!);
  }

  static String? optionalMoney(String? text) {
    final r = SettingsInput.parseOptionalMoney(text ?? '');
    return r.isOk ? null : ValidationMessages.money(r.error!);
  }

  void dispose() {
    for (final c in [
      dailyRate,
      commuteRate,
      maxCommute,
      savings,
      wants,
      family,
    ]) {
      c.dispose();
    }
  }
}
