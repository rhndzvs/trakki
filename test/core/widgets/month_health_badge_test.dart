import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/widgets/month_health_badge.dart';
import 'package:trakki/domain/plan/plan_domain.dart';

void main() {
  testWidgets('every month health has a labelled badge', (tester) async {
    const labels = {
      PlanMonthHealth.needsFixing: 'Over 100%',
      PlanMonthHealth.needsIncome: 'Add daily rate',
      PlanMonthHealth.overBudget: 'Over budget',
      PlanMonthHealth.nearLimit: 'Near limit',
      PlanMonthHealth.onTrack: 'On track',
    };
    for (final h in PlanMonthHealth.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MonthHealthBadge(health: h)),
        ),
      );
      expect(find.text(labels[h]!), findsOneWidget);
    }
  });
}
