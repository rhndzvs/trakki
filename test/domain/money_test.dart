import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/domain.dart';

void main() {
  test('percentOf rounds down to a whole centavo', () {
    expect(percentOf(824000, 30), 247200);
    expect(percentOf(10001, 33.33), 3333);
    expect(percentOf(999, 12.5), 124); // 124.875
    expect(percentOf(0, 50), 0);
  });
}
