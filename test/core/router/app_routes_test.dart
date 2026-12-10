import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/router/app_routes.dart';

void main() {
  test('monthIdIn finds the month on a detail page only', () {
    expect(AppRoutes.monthIdIn(AppRoutes.month(7)), 7);
    expect(AppRoutes.monthIdIn(AppRoutes.months), isNull);
    expect(AppRoutes.monthIdIn(AppRoutes.dashboard), isNull);
    expect(AppRoutes.monthIdIn('/months/abc'), isNull);
  });
}
