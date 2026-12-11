import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatters/formatters.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/providers/plan_providers.dart';
import '../../../data/providers/today_provider.dart';
import '../../../domain/plan/plan_domain.dart';

/// Shown once, right after setup: a short welcome, then the Dashboard.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planProvider).value;
    if (plan == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final today = ref.watch(todayProvider);
    final months = planMonths(plan, today).length;
    final end = plan.endDate ?? lastPlanMonth(plan, today).lastDay;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: _DoneMark()),
                  const SizedBox(height: AppSpacing.xxl),
                  Semantics(
                    header: true,
                    child: const Text(
                      "You're all set!",
                      style: AppTextStyles.screenTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Trakki made $months monthly '
                    '${months == 1 ? 'budget' : 'budgets'} for '
                    '${Formatters.dateRange(plan.startDate, end)}.'
                    '${plan.defaultDailyRate == null ? ' Add your daily rate to a month to see its allowance.' : ''}',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedOnTint,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: const Text('Go to Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A success check that grows in once. Appears at full size straight away
/// when the system asks for reduced motion.
class _DoneMark extends StatelessWidget {
  const _DoneMark();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: AppMotion.of(context, AppMotion.celebrate),
      curve: AppMotion.curve,
      builder: (context, t, child) => Opacity(
        opacity: ((t - 0.6) / 0.4).clamp(0, 1),
        child: Transform.scale(scale: t, child: child),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.calculatedTint,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_circle_rounded,
          size: AppSpacing.xxxl,
          color: AppColors.success,
          semanticLabel: 'Setup complete',
        ),
      ),
    );
  }
}
