import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/formatters/formatters.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/core/theme/app_spacing.dart';
import 'package:trakki/core/theme/app_text_styles.dart';
import 'package:trakki/core/theme/app_theme.dart';
import 'package:trakki/domain/plan/plan_domain.dart';
import 'package:trakki/features/dashboard/presentation/kpi_card.dart';
import 'package:trakki/features/dashboard/presentation/kpi_row.dart';
import 'package:trakki/features/dashboard/presentation/split_donut.dart';
import 'package:trakki/features/dashboard/presentation/split_legend.dart';
import 'package:trakki/features/month_detail/presentation/commute_section.dart';
import 'package:trakki/features/months/presentation/month_card.dart';

import 'helpers/plan_fixtures.dart';

/// Long amounts in the narrowest places, at normal and "Large" text, on a
/// 360-wide phone (DESIGN.md "Typography"). These tests load the real
/// Plus Jakarta Sans, so widths match the phone, not the test font.
void main() {
  const amounts = [176000, 10000000, 123456789]; // ₱1,760.00 … ₱1,234,567.89
  const scales = [1.0, 1.3];
  const november = MonthRef(2026, 11);

  setUpAll(() async {
    final loader = FontLoader(AppTextStyles.fontFamily);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load(
          'assets/fonts/plus_jakarta_sans/PlusJakartaSans-$weight.ttf',
        ),
      );
    }
    await loader.load();
  });

  /// Pumps [child] in a 360 × 1600 phone at [scale], inside the screen's
  /// 16 px side padding, and checks nothing overflowed.
  Future<void> pump(WidgetTester tester, double scale, Widget child) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: child,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Finder spoken(String text) =>
      find.bySemanticsLabel(RegExp(RegExp.escape(text)));

  /// The Intern plan's November with an allowance of [income]: one workday
  /// at that daily rate.
  PlanMonthView novemberWith(PlanFixture plan, int income, {int days = 0}) =>
      buildPlanMonthView(
        plan: plan.plan,
        categories: plan.categories,
        month: plan.month(
          november,
          income: income,
          workdays: 1,
          values: {'Commute': days},
        ),
        entries: const [],
      );

  for (final scale in scales) {
    group('at text scale $scale', () {
      for (final amount in amounts) {
        final full = Formatters.currency(amount);

        testWidgets('KPI cards fit $full', (tester) async {
          final handle = tester.ensureSemantics();
          Widget card(String label) => KpiCard(
            label: label,
            centavos: amount,
            icon: Icons.savings_rounded,
            color: AppColors.primary,
          );
          await pump(
            tester,
            scale,
            KpiRow(
              left: card('Total Savings'),
              right: card('Total Wants Expenses'),
            ),
          );
          expect(spoken('Total Savings: $full'), findsOneWidget);
          expect(spoken('Total Wants Expenses: $full'), findsOneWidget);
          handle.dispose();
        });

        testWidgets('the donut centre and legend fit $full', (tester) async {
          final handle = tester.ensureSemantics();
          final view = novemberWith(PlanFixture(internDraft()), amount);
          final split = planSplitOf(view.result);
          await pump(
            tester,
            scale,
            Column(
              children: [
                SplitDonut(month: view, split: split),
                SplitLegend(month: view, split: split),
              ],
            ),
          );
          // The centre stays inside the hole.
          final centre = tester.getSize(
            find
                .descendant(
                  of: find.byType(SplitDonut),
                  matching: find.byType(Column),
                )
                .first,
          );
          expect(centre.width, lessThanOrEqualTo(SplitDonut.centreWidth));
          expect(spoken(full), findsWidgets);
          for (final s in split.slices) {
            expect(find.text(Formatters.currency(s.amount)), findsWidgets);
          }
          handle.dispose();
        });

        testWidgets('a month card fits $full', (tester) async {
          final view = novemberWith(PlanFixture(internDraft()), amount);
          await pump(tester, scale, MonthCard(view: view));
          expect(find.text(full), findsOneWidget);
        });

        testWidgets('the Commute budget and cost fit $full', (tester) async {
          final handle = tester.ensureSemantics();
          // A per-day category whose budget and one day's cost are both
          // [amount].
          final base = internDraft();
          final plan = PlanFixture(
            PlanDraft(
              name: base.name,
              startDate: base.startDate,
              endDate: base.endDate,
              incomeMode: base.incomeMode,
              defaultDailyRate: base.defaultDailyRate,
              categories: [
                for (final c in base.categories)
                  c.kind == CategoryKind.perDay
                      ? c.copyWith(
                          ratePerDay: () => amount,
                          monthlyCap: () => amount,
                        )
                      : c,
              ],
            ),
          );
          final view = novemberWith(plan, amount * 2, days: 1);
          final commute = plan['Commute'];
          expect(view.result[commute.id]!.budget, amount);
          expect(view.result[commute.id]!.actual, amount);
          await pump(
            tester,
            scale,
            CommuteSection(view: view, category: commute, onChanged: (_) {}),
          );
          expect(spoken('Budget, calculated automatically: $full'), findsOne);
          expect(spoken('Cost, calculated automatically: $full'), findsOne);
          // Each amount on one line: never broken across two.
          for (final label in ['Budget', 'Cost']) {
            final value = find.descendant(
              of: find
                  .ancestor(of: find.text(label), matching: find.byType(Column))
                  .first,
              matching: find.text(full),
            );
            // One line is about 1.3 font sizes tall; two would be 2.6.
            final fontSize = AppTextStyles.money.fontSize! * scale;
            expect(tester.getSize(value).height, lessThan(fontSize * 1.8));
          }
          handle.dispose();
        });
      }
    });
  }

  test('the real font is loaded, and it has tabular figures', () {
    double width(String text, {bool tabular = true}) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: tabular
              ? AppTextStyles.kpiValue
              : AppTextStyles.kpiValue.copyWith(fontFeatures: const []),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return painter.width;
    }

    // Proportional digits differ, so this is Plus Jakarta Sans and not
    // the test font, whose glyphs are all one width.
    expect(
      width('111111', tabular: false),
      lessThan(width('000000', tabular: false)),
    );
    expect(width('111111'), width('000000'));
  });
}
