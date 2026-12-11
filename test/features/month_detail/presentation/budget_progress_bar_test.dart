import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/theme/app_colors.dart';
import 'package:trakki/domain/plan/plan_domain.dart';
import 'package:trakki/features/month_detail/presentation/budget_progress_bar.dart';

import '../../../helpers/plan_fixtures.dart';

void main() {
  final intern = PlanFixture(internDraft());

  Future<LinearProgressIndicator> pumpBar(
    WidgetTester tester,
    Category category,
    int budget,
    int actual,
    BudgetStatus status,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BudgetProgressBar(
            data: CategoryResult(
              category: category,
              budget: budget,
              actual: actual,
              status: status,
            ),
          ),
        ),
      ),
    );
    return tester.widget(find.byType(LinearProgressIndicator));
  }

  testWidgets('on track uses the category color and shows what is left', (
    tester,
  ) async {
    final bar = await pumpBar(
      tester,
      intern['Wants'],
      164800,
      50000,
      BudgetStatus.onTrack,
    );
    expect(bar.color, AppColors.wants);
    expect(bar.value, closeTo(50000 / 164800, 1e-9));
    expect(find.text('₱1,148.00 left'), findsOneWidget);
  });

  testWidgets('near limit turns warning with an icon', (tester) async {
    final bar = await pumpBar(
      tester,
      intern['Wants'],
      164800,
      150000,
      BudgetStatus.nearLimit,
    );
    expect(bar.color, AppColors.warning);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('₱148.00 left · near limit'), findsOneWidget);
  });

  testWidgets('over budget turns error, fills up and says how much over', (
    tester,
  ) async {
    final bar = await pumpBar(
      tester,
      intern['Family Support'],
      247200,
      279200,
      BudgetStatus.overBudget,
    );
    expect(bar.color, AppColors.error);
    expect(bar.value, 1.0);
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    expect(find.text('₱320.00 over'), findsOneWidget);
  });

  testWidgets('savings above goal is good news', (tester) async {
    await pumpBar(
      tester,
      intern['Savings'],
      412000,
      500000,
      BudgetStatus.goalReached,
    );
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('Goal reached · ₱880.00 extra'), findsOneWidget);
  });

  testWidgets('savings below goal is neutral', (tester) async {
    final bar = await pumpBar(
      tester,
      intern['Savings'],
      412000,
      12000,
      BudgetStatus.belowGoal,
    );
    expect(bar.color, AppColors.savings);
    expect(find.byType(Icon), findsNothing);
    expect(find.text('₱4,000.00 to go'), findsOneWidget);
  });

  testWidgets('zero budget and zero spending shows an empty bar', (
    tester,
  ) async {
    final bar = await pumpBar(
      tester,
      intern['Wants'],
      0,
      0,
      BudgetStatus.onTrack,
    );
    expect(bar.value, 0);
  });
}
