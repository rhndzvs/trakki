import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/router/app_redirect.dart';
import 'package:trakki/core/router/app_routes.dart';
import 'package:trakki/domain/budget_settings.dart';

void main() {
  const loading = AsyncValue<BudgetSettings?>.loading();
  const notSetUp = AsyncValue<BudgetSettings?>.data(null);
  final setUp = AsyncValue<BudgetSettings?>.data(BudgetSettings.defaults());
  final failed = AsyncValue<BudgetSettings?>.error('x', StackTrace.empty);

  test('shows the loading screen while settings load or fail', () {
    expect(appRedirect(loading, AppRoutes.months), AppRoutes.loading);
    expect(appRedirect(loading, AppRoutes.loading), isNull);
    expect(appRedirect(failed, AppRoutes.settings), AppRoutes.loading);
  });

  test('sends everyone to Setup before setup is done', () {
    expect(appRedirect(notSetUp, AppRoutes.months), AppRoutes.setup);
    expect(appRedirect(notSetUp, AppRoutes.loading), AppRoutes.setup);
    expect(appRedirect(notSetUp, AppRoutes.setup), isNull);
  });

  test('after setup, leaves Setup and loading for home', () {
    expect(appRedirect(setUp, AppRoutes.setup), AppRoutes.home);
    expect(appRedirect(setUp, AppRoutes.loading), AppRoutes.home);
    expect(appRedirect(setUp, AppRoutes.settings), isNull);
    expect(appRedirect(setUp, AppRoutes.dashboard), isNull);
  });
}
