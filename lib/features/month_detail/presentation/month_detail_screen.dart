import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/month_health_badge.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/settings_provider.dart';
import '../../../domain/domain.dart';
import '../providers/month_view_provider.dart';
import 'add_entry_sheet.dart';
import 'allowance_section.dart';
import 'category_section.dart';
import 'commute_section.dart';
import 'month_split_section.dart';

/// One month: inputs, live calculations, warnings and entries.
class MonthDetailScreen extends ConsumerWidget {
  const MonthDetailScreen({super.key, required this.monthId});

  final int monthId;

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(monthViewProvider(monthId));
    final settings = ref.watch(settingsProvider).value;

    return switch (view) {
      AsyncData(value: final MonthView v) when settings != null => Scaffold(
        appBar: AppBar(title: Text(Formatters.monthYear(v.span.start))),
        body: _body(context, ref, v, settings),
      ),
      AsyncData() || AsyncError() => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.search_off_rounded,
          message:
              "This month couldn't be found. It may have been removed. "
              'Pick a month from your list.',
          actionLabel: 'Back to Months',
          onAction: () => context.go(AppRoutes.months),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    MonthView v,
    BudgetSettings settings,
  ) {
    Future<void> save(MonthInputs inputs) async {
      try {
        await ref.read(monthRepositoryProvider).updateInputs(monthId, inputs);
      } catch (_) {
        if (context.mounted) {
          _showError(
            context,
            "Couldn't save that change. Check the value and try again.",
          );
        }
      }
    }

    Future<void> add(BudgetCategory category) async {
      final entry = await showAddEntrySheet(
        context,
        category: category,
        span: v.span,
      );
      if (entry == null) return;
      try {
        await ref.read(entryRepositoryProvider).add(monthId, entry);
      } catch (_) {
        if (context.mounted) {
          _showError(context, "Couldn't add that entry. Try adding it again.");
        }
      }
    }

    Future<void> delete(Entry entry) async {
      final repo = ref.read(entryRepositoryProvider);
      try {
        await repo.delete(entry.id!);
      } catch (_) {
        if (context.mounted) {
          _showError(context, "Couldn't delete that entry. Try again.");
        }
        return;
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Entry deleted.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                try {
                  await repo.add(monthId, entry);
                } catch (_) {
                  if (context.mounted) {
                    _showError(
                      context,
                      "Couldn't bring that entry back. Add it again.",
                    );
                  }
                }
              },
            ),
          ),
        );
    }

    // Keyed by month so input fields start fresh for each month.
    Key key(String section) => ValueKey('$section-$monthId');

    // A plain scroll view, not a lazy list: sections keep their typed text
    // when scrolled out of view.
    return SingleChildScrollView(
      padding: ContentWidth.padding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                Formatters.dateRange(v.span.start, v.span.end),
                style: AppTextStyles.label,
              ),
              MonthHealthBadge(health: v.health),
            ],
          ),
          if (!v.insideInternship) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Outside your internship dates. Kept so your entries aren\'t lost.',
              style: AppTextStyles.label,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AllowanceSection(key: key('allowance'), view: v, onChanged: save),
          const SizedBox(height: AppSpacing.lg),
          CommuteSection(
            key: key('commute'),
            view: v,
            commuteRatePerDay: settings.commuteRatePerDay,
            onChanged: save,
          ),
          const SizedBox(height: AppSpacing.lg),
          MonthSplitSection(key: key('split'), view: v, onChanged: save),
          for (final c in BudgetCategory.itemized) ...[
            const SizedBox(height: AppSpacing.lg),
            CategorySection(
              category: c,
              view: v,
              onAdd: () => add(c),
              onDelete: delete,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
