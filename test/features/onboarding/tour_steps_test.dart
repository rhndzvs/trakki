import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_demo_data.dart';
import 'package:trakki/features/onboarding/presentation/widgets/tour/tour_steps.dart';

void main() {
  group('TourSteps', () {
    test('at: plays once over 3.5 s, then stays at full', () {
      expect(TourSteps.at(Duration.zero), 0);
      expect(TourSteps.at(const Duration(milliseconds: 1750)), 50);
      expect(TourSteps.at(const Duration(milliseconds: 3499)), 99);
      expect(TourSteps.at(const Duration(milliseconds: 3500)), TourSteps.full);
      expect(TourSteps.at(const Duration(minutes: 5)), TourSteps.full);
    });

    test('timeOf: the time a step is reached', () {
      for (final step in [0, 33, 76, TourSteps.full]) {
        expect(TourSteps.at(TourSteps.timeOf(step)), step);
      }
    });

    test('window: 0 before, full after, whole steps between', () {
      expect(TourSteps.window(10, 20, 40), 0);
      expect(TourSteps.window(20, 20, 40), 0);
      expect(TourSteps.window(25, 20, 40), 25);
      expect(TourSteps.window(30, 20, 40), 50);
      expect(TourSteps.window(40, 20, 40), TourSteps.full);
      expect(TourSteps.window(90, 20, 40), TourSteps.full);
      // 1/3 of the way rounds down to a whole step.
      expect(TourSteps.window(1, 0, 3), 33);
    });

    test('money: integer math, exact at full, rounds down between', () {
      const amount = Money(176000);
      expect(TourSteps.money(amount, 0), Money.zero);
      expect(TourSteps.money(amount, 50), const Money(88000));
      expect(TourSteps.money(const Money(1), 50), Money.zero);
      expect(TourSteps.money(const Money(33333), 33), const Money(10999));
      expect(TourSteps.money(amount, TourSteps.full), amount);
    });

    test('scale: basis points and other whole numbers', () {
      expect(TourSteps.scale(3000, 50), 1500);
      expect(TourSteps.scale(1257, 33), 414);
      expect(TourSteps.scale(1257, TourSteps.full), 1257);
    });
  });

  group('TourDemoData (PRD 6.5 reference case)', () {
    test('the Intern starter on ₱14,000.00', () {
      expect(TourDemoData.income, const Money(1400000));
      expect(TourDemoData.plan.map((l) => l.category.name), [
        'Commute',
        'Savings',
        'Wants',
        'Family Support',
      ]);
      expect(TourDemoData.plan.map((l) => l.amount), const [
        Money(176000),
        Money(420000),
        Money(280000),
        Money(420000),
      ]);
      expect(TourDemoData.plan.map((l) => l.shareBasisPoints), [
        1257,
        3000,
        2000,
        3000,
      ]);
      expect(TourDemoData.allocated, const Money(1296000));
      expect(TourDemoData.unallocated, const Money(104000));
    });

    test('icons and colors come from the template', () {
      final commute = TourDemoData.plan.first.category;
      expect(commute.iconKey, 'bus');
      expect(commute.colorKey, 'sky');
      expect(commute.kind, CategoryKind.rateQuantity);
    });

    test('track demo lines: Wants and Savings with the leftover', () {
      expect(TourDemoData.wants.amount, const Money(280000));
      expect(TourDemoData.savings.category.kind, CategoryKind.savings);
      expect(TourDemoData.savingsTarget, const Money(524000));
      expect(
        TourDemoData.wants.amount - TourDemoData.lunch,
        const Money(245000),
      );
    });
  });
}
