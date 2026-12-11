import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/router/app_routes.dart';

void main() {
  test('monthIdIn finds the month on a detail page only', () {
    const id = '1b4e28ba-2fa1-41d2-883f-0016d3cca427';
    expect(AppRoutes.month(id), '/months/$id');
    expect(AppRoutes.monthIdIn(AppRoutes.month(id)), id);
    expect(AppRoutes.monthIdIn(AppRoutes.months), isNull);
    expect(AppRoutes.monthIdIn(AppRoutes.dashboard), isNull);
    expect(AppRoutes.monthIdIn('/months/$id/more'), isNull);
  });
}
