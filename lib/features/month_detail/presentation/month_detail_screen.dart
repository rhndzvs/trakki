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
import '../../../domain/plan/plan_domain.dart';
import '../providers/month_view_provider.dart';
import '../../../core/widgets/add_entry_flow.dart';
import 'category_section.dart';
import 'commute_section.dart';
import 'month_split_section.dart';
import 'month_hero_card.dart';

/// One month: inputs, live calculations, warnings and entries.
class MonthDetailScreen extends ConsumerWidget {
  const MonthDetailScreen({super.key, required this.monthId});

  final String monthId;

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(monthViewProvider(monthId));

    return switch (view) {
      AsyncData(value: final PlanMonthView v) => Scaffold(
        appBar: AppBar(title: Text(Formatters.monthYear(v.span.start))),
        body: _body(context, ref, v),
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

  Widget _body(BuildContext context, WidgetRef ref, PlanMonthView v) {
    Future<void> save(PlanMonth month) async {
      try {
        await ref.read(planMonthRepositoryProvider).update(month);
      } catch (_) {
        if (context.mounted) {
          _showError(
            context,
            "Couldn't save that change. Check the value and try again.",
          );
        }
      }
    }

    Future<void> add(Category category) => addEntryFlow(
      context,
      ref,
      category: category,
      openMonthId: monthId,
      onlyThatMonth: true,
    );

    Future<void> delete(PlanEntry entry) async {
      final repo = ref.read(planEntryRepositoryProvider);
      try {
        await repo.delete(entry.id);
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
                  // The same entry comes back, with its id.
                  await repo.restore(entry.id);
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

    // The month's categories, in the plan's order: per-day costs first,
    // then the split, then each category that takes entries.
    final perDay = [
      for (final r in v.result.categories)
        if (r.category.kind == CategoryKind.perDay) r.category,
    ];
    final itemized = [
      for (final r in v.result.categories)
        if (r.category.kind.isItemized) r.category,
    ];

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
                style: AppTextStyles.labelOnPage,
              ),
              MonthHealthBadge(health: v.health),
            ],
          ),
          if (!v.insidePlan) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Outside your internship dates. Kept so your entries aren\'t lost.',
              style: AppTextStyles.labelOnPage,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          MonthHeroCard(key: key('allowance'), view: v, onChanged: save),
          const SizedBox(height: AppSpacing.lg),
          for (final c in perDay) ...[
            CommuteSection(
              key: key('perDay-${c.id}'),
              view: v,
              category: c,
              onChanged: save,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          MonthSplitSection(key: key('split'), view: v, onChanged: save),
          for (final c in itemized) ...[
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
