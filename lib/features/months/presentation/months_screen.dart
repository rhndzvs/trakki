import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/settings_button.dart';
import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/providers/plan_month_views_provider.dart';
import '../../../data/providers/plan_providers.dart';
import 'month_card.dart';

/// Every month of the internship, oldest first.
class MonthsScreen extends ConsumerWidget {
  const MonthsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final views = ref.watch(planMonthViewsProvider);
    final plan = ref.watch(planProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Months'),
        titleSpacing: ContentWidth.titleSpacing(context),
        actions: const [SettingsButton()],
      ),
      body: switch (views) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.calendar_month_rounded,
          message: 'No months yet. Check your internship dates in Settings.',
          actionLabel: 'Open Settings',
          onAction: () => context.push(AppRoutes.settings),
        ),
        AsyncData(:final value) => ListView.separated(
          padding: ContentWidth.padding(context),
          itemCount: value.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, i) {
            if (i == 0) {
              final insideCount = value.where((v) => v.insidePlan).length;
              final end = plan?.endDate;
              return Text(
                plan == null
                    ? ''
                    : '${end == null ? 'From ${Formatters.date(plan.startDate)}' : Formatters.dateRange(plan.startDate, end)}'
                          ' · $insideCount ${insideCount == 1 ? 'month' : 'months'}',
                style: AppTextStyles.labelOnPage,
              );
            }
            final view = value[i - 1];
            return MonthCard(
              view: view,
              onTap: () => context.go(AppRoutes.month(view.month.id)),
            );
          },
        ),
        AsyncError() => const EmptyState(
          icon: Icons.error_rounded,
          message:
              "Your months couldn't be loaded. Close the app and open it "
              'again.',
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
