import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/features/dashboard/presentation/chart_axis.dart';

void main() {
  test('picks round steps that fit the largest value', () {
    // ₱11,500 → steps of ₱5k up to ₱15k.
    var a = niceAxis(1150000);
    expect(a.interval, 5000);
    expect(a.maxY, 15000);

    // ₱3,500 → steps of ₱1k up to ₱4k.
    a = niceAxis(350000);
    expect(a.interval, 1000);
    expect(a.maxY, 4000);

    // ₱65,000 → steps of ₱20k up to ₱80k.
    a = niceAxis(6500000);
    expect(a.interval, 20000);
    expect(a.maxY, 80000);
  });

  test('a value right on a step is kept as the top', () {
    final a = niceAxis(800000);
    expect(a.interval, 2000);
    expect(a.maxY, 8000);
  });

  test('zero or negative gives a small safe axis', () {
    expect(niceAxis(0).maxY, 1);
    expect(niceAxis(-5).interval, 1);
  });
}
