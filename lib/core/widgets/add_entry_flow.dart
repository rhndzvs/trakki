import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers/plan_month_views_provider.dart';
import '../../data/providers/repository_providers.dart';
import '../../data/providers/today_provider.dart';
import '../../domain/plan/plan_domain.dart';
import '../messages/entry_messages.dart';
import 'add_entry_sheet.dart';

/// Asks for one entry, saves it and confirms. The one way entries are added,
/// from the center Add button and from a month's "Add Wants" style buttons.
/// Every screen updates by itself once the entry is saved, since they all
/// watch the same providers.
///
/// - [category]: fixed category, or null to let the user choose.
/// - [openMonthId]: the month on screen, if any; the sheet starts there.
/// - [onlyThatMonth]: keep the entry in [openMonthId]'s month (no switching).
Future<void> addEntryFlow(
  BuildContext context,
  WidgetRef ref, {
  Category? category,
  String? openMonthId,
  bool onlyThatMonth = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  // Read now: the calling screen may be gone by the time the sheet closes.
  final repo = ref.read(planEntryRepositoryProvider);
  final today = ref.read(todayProvider);
  var months = sortedPlanMonths(
    ref.read(planMonthViewsProvider).value ?? const [],
  );
  var index = quickAddPlanMonthIndex(months, today, openMonthId: openMonthId);
  if (onlyThatMonth && index >= 0) {
    months = [months[index]];
    index = 0;
  }
  if (index < 0) return say(EntryMessages.noMonths);

  final result = await showAddEntrySheet(
    context,
    months: months,
    initialIndex: index,
    today: today,
    category: category,
  );
  if (result == null) return;

  try {
    await repo.add(
      monthId: result.month.month.id,
      categoryId: result.category.id,
      date: result.date,
      note: result.note,
      amount: result.amount,
    );
  } catch (_) {
    return say(EntryMessages.notAdded);
  }
  say(EntryMessages.added(result.amount, result.category, result.month));
}
