import 'dart:math';

/// A y-axis in pesos with round steps, for example 0, 2k, 4k, 6k, 8k.
class ChartAxis {
  const ChartAxis({required this.maxY, required this.interval});

  final double maxY;
  final double interval;
}

/// Picks about four round steps that fit [maxCentavos].
ChartAxis niceAxis(int maxCentavos) {
  final max = maxCentavos / 100;
  if (max <= 0) return const ChartAxis(maxY: 1, interval: 1);
  final rough = max / 4;
  final magnitude = pow(10, (log(rough) / ln10).floor()).toDouble();
  for (final m in const [1, 2, 2.5, 5, 10]) {
    final step = m * magnitude;
    if (rough <= step) {
      return ChartAxis(maxY: (max / step).ceil() * step, interval: step);
    }
  }
  // Unreachable: rough is always at most 10 × its magnitude.
  return ChartAxis(maxY: max, interval: max);
}
