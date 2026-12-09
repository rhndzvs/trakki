import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('percentOf rounds down to a whole centavo', () {
    expect(percentOf(824000, 30), 247200);
    expect(percentOf(10001, 33.33), 3333);
    expect(percentOf(999, 12.5), 124); // 124.875
    expect(percentOf(0, 50), 0);
  });

  test('allocationBasisPoints adds percentages exactly', () {
    expect(allocationBasisPoints(30, 20, 30), 8000);
    expect(allocationBasisPoints(33.3, 33.3, 33.4), 10000);
  });

  test('isOverAllocated only above 100', () {
    expect(isOverAllocated(50, 20, 30), isFalse);
    expect(isOverAllocated(50, 30, 30), isTrue);
    expect(isOverAllocated(50, 20, 30.01), isTrue);
  });
}
