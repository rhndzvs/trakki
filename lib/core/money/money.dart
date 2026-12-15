/// An exact amount of money in minor units (centavos). `Money(150000)` is
/// 1,500.00. All math is integer math, so there is never a rounding drift.
///
/// Immutable. Pure Dart, so `domain/` can use it without Flutter.
class Money implements Comparable<Money> {
  const Money(this.minor);

  static const Money zero = Money(0);

  /// Amount in centavos. Negative means money owed or over budget.
  final int minor;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  Money operator +(Money other) => Money(minor + other.minor);
  Money operator -(Money other) => Money(minor - other.minor);
  Money operator -() => Money(-minor);

  Money times(int n) => Money(minor * n);

  /// Returns [basisPoints] / 10000 of this amount (3000 = 30%).
  ///
  /// Rounds half up (away from zero for negatives) to the nearest centavo.
  /// Done with integers only, so a value like 0.5 centavo is never at the
  /// mercy of floating point.
  Money percent(int basisPoints) {
    final product = minor * basisPoints;
    const divisor = 10000;
    const half = divisor ~/ 2;
    if (product >= 0) {
      return Money((product + half) ~/ divisor);
    }
    return Money(-((-product + half) ~/ divisor));
  }

  /// This amount as whole basis points of [total] (10000 = 100%).
  ///
  /// Truncates toward zero, so 99.995% reads 9999 and never shows 100%
  /// before the amount is really reached. Not clamped: 150% gives 15000.
  /// Throws [ArgumentError] when [total] is zero; callers decide what that
  /// means.
  int basisPointsOf(Money total) {
    if (total.isZero) {
      throw ArgumentError.value(total, 'total', 'must not be zero');
    }
    return (minor * 10000) ~/ total.minor;
  }

  @override
  int compareTo(Money other) => minor.compareTo(other.minor);

  bool operator <(Money other) => minor < other.minor;
  bool operator <=(Money other) => minor <= other.minor;
  bool operator >(Money other) => minor > other.minor;
  bool operator >=(Money other) => minor >= other.minor;

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor;

  @override
  int get hashCode => minor.hashCode;

  @override
  String toString() => 'Money($minor)';
}
