import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/widgets/month_health_badge.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  testWidgets('every month health has a labelled badge', (tester) async {
    const labels = {
      MonthHealth.needsFixing: 'Over 100%',
      MonthHealth.needsDailyRate: 'Add daily rate',
      MonthHealth.overBudget: 'Over budget',
      MonthHealth.nearLimit: 'Near limit',
      MonthHealth.onTrack: 'On track',
    };
    for (final h in MonthHealth.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MonthHealthBadge(health: h)),
        ),
      );
      expect(find.text(labels[h]!), findsOneWidget);
    }
  });
}
