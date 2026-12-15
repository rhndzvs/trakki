import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';

void main() {
  group('Money arithmetic', () {
    test('adds and subtracts', () {
      expect(const Money(150000) + const Money(1000), const Money(151000));
      expect(const Money(1000) - const Money(1500), const Money(-500));
    });

    test('negates', () {
      expect(-const Money(500), const Money(-500));
    });

    test('times multiplies by a count', () {
      // Commute: ₱220 × 8 onsite days = ₱1,760.
      expect(const Money(22000).times(8), const Money(176000));
      expect(const Money(22000).times(0), Money.zero);
    });

    test('zero constant', () {
      expect(Money.zero.minor, 0);
      expect(Money.zero.isZero, isTrue);
      expect(Money.zero.isNegative, isFalse);
      expect(Money.zero.isPositive, isFalse);
    });

    test('handles large amounts without overflow', () {
      const billion = Money(100000000000); // ₱1,000,000,000.00
      expect(billion.times(1000).minor, 100000000000000);
      expect(billion.percent(3000), const Money(30000000000));
    });
  });

  group('Money.percent', () {
    test('exact results need no rounding', () {
      // Intern reference: 30% of ₱14,000 = ₱4,200.
      expect(const Money(1400000).percent(3000), const Money(420000));
      expect(const Money(1400000).percent(2000), const Money(280000));
    });

    test('rounds up at exactly half a centavo', () {
      // 50% of 1 centavo = 0.5 → 1.
      expect(const Money(1).percent(5000), const Money(1));
      // 15% of 10 centavos = 1.5 → 2.
      expect(const Money(10).percent(1500), const Money(2));
    });

    test('rounds down below half a centavo', () {
      // 33.33% of 100 centavos = 33.33 → 33.
      expect(const Money(100).percent(3333), const Money(33));
      // 14% of 3 centavos = 0.42 → 0.
      expect(const Money(3).percent(1400), Money.zero);
    });

    test('rounds up above half a centavo', () {
      // 66.67% of 100 centavos = 66.67 → 67.
      expect(const Money(100).percent(6667), const Money(67));
    });

    test('negative amounts round half away from zero', () {
      expect(const Money(-1).percent(5000), const Money(-1));
      expect(const Money(-100).percent(3333), const Money(-33));
    });

    test('zero income gives zero for any percent', () {
      expect(Money.zero.percent(3000), Money.zero);
      expect(Money.zero.percent(10000), Money.zero);
    });

    test('zero percent gives zero', () {
      expect(const Money(1400000).percent(0), Money.zero);
    });

    test('100 percent returns the same amount', () {
      expect(const Money(123456).percent(10000), const Money(123456));
    });
  });

  group('Money comparison and equality', () {
    test('equal when minor units match', () {
      expect(const Money(100), const Money(100));
      expect(const Money(100) == const Money(101), isFalse);
      expect(const Money(100).hashCode, const Money(100).hashCode);
    });

    test('comparison operators', () {
      const a = Money(100);
      const b = Money(200);
      expect(a < b, isTrue);
      expect(a <= b, isTrue);
      expect(a <= const Money(100), isTrue);
      expect(b > a, isTrue);
      expect(b >= a, isTrue);
      expect(a > b, isFalse);
    });

    test('compareTo sorts amounts', () {
      final list = [const Money(300), const Money(-5), const Money(100)]
        ..sort();
      expect(list, [const Money(-5), const Money(100), const Money(300)]);
    });
  });

  group('Money.basisPointsOf', () {
    test('exact shares', () {
      expect(const Money(420000).basisPointsOf(const Money(1400000)), 3000);
      expect(const Money(176000).basisPointsOf(const Money(176000)), 10000);
    });

    test('truncates instead of rounding up to 100%', () {
      // 99.995% of the total.
      expect(const Money(19999).basisPointsOf(const Money(20000)), 9999);
      // 89.99%.
      expect(const Money(899900).basisPointsOf(const Money(1000000)), 8999);
    });

    test('is not clamped above 100%', () {
      expect(const Money(150).basisPointsOf(const Money(100)), 15000);
    });

    test('zero amount gives zero', () {
      expect(Money.zero.basisPointsOf(const Money(500)), 0);
    });

    test('handles large amounts', () {
      const billion = Money(100000000000);
      expect(billion.basisPointsOf(billion.times(4)), 2500);
    });

    test('throws when the total is zero', () {
      expect(
        () => const Money(1).basisPointsOf(Money.zero),
        throwsArgumentError,
      );
    });
  });
}
