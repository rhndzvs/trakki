import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/router/app_redirect.dart';
import 'package:trakki/core/router/app_routes.dart';
import 'package:trakki/domain/plan/plan.dart';

import '../../helpers/plan_fixtures.dart';

void main() {
  const loading = AsyncValue<Plan?>.loading();
  const notSetUp = AsyncValue<Plan?>.data(null);
  final setUp = AsyncValue<Plan?>.data(PlanFixture(internDraft()).plan);
  final failed = AsyncValue<Plan?>.error('x', StackTrace.empty);

  const introLoading = AsyncValue<bool>.loading();
  const introNew = AsyncValue<bool>.data(false);
  const introSeen = AsyncValue<bool>.data(true);

  test('shows the loading screen while either value loads or fails', () {
    expect(
      appRedirect(loading, introSeen, AppRoutes.months),
      AppRoutes.loading,
    );
    expect(appRedirect(loading, introSeen, AppRoutes.loading), isNull);
    expect(
      appRedirect(failed, introSeen, AppRoutes.settings),
      AppRoutes.loading,
    );
    expect(appRedirect(setUp, introLoading, AppRoutes.home), AppRoutes.loading);
    expect(
      appRedirect(setUp, AsyncValue.error('x', StackTrace.empty), '/'),
      AppRoutes.loading,
    );
  });

  test('first launch: the intro comes before everything else', () {
    expect(appRedirect(notSetUp, introNew, AppRoutes.loading), AppRoutes.intro);
    expect(appRedirect(notSetUp, introNew, AppRoutes.setup), AppRoutes.intro);
    expect(appRedirect(notSetUp, introNew, AppRoutes.months), AppRoutes.intro);
    expect(appRedirect(notSetUp, introNew, AppRoutes.intro), isNull);
  });

  test('after the intro, Setup until it is done', () {
    expect(appRedirect(notSetUp, introSeen, AppRoutes.intro), AppRoutes.setup);
    expect(appRedirect(notSetUp, introSeen, AppRoutes.months), AppRoutes.setup);
    expect(
      appRedirect(notSetUp, introSeen, AppRoutes.welcome),
      AppRoutes.setup,
    );
    expect(appRedirect(notSetUp, introSeen, AppRoutes.setup), isNull);
    // Setup can reopen the intro on top of itself.
    expect(appRedirect(notSetUp, introSeen, AppRoutes.setupIntro), isNull);
    expect(
      appRedirect(notSetUp, introNew, AppRoutes.setupIntro),
      AppRoutes.intro,
    );
  });

  test('finishing setup moves from Setup to the welcome screen', () {
    expect(appRedirect(setUp, introSeen, AppRoutes.setup), AppRoutes.welcome);
    expect(appRedirect(setUp, introSeen, AppRoutes.welcome), isNull);
  });

  test('after setup, loading leads home and the app is open', () {
    expect(appRedirect(setUp, introSeen, AppRoutes.loading), AppRoutes.home);
    expect(appRedirect(setUp, introSeen, AppRoutes.settings), isNull);
    expect(appRedirect(setUp, introSeen, AppRoutes.dashboard), isNull);
  });

  test('people who already have data never get the intro forced on them', () {
    expect(appRedirect(setUp, introNew, AppRoutes.loading), AppRoutes.home);
    expect(appRedirect(setUp, introNew, AppRoutes.dashboard), isNull);
  });

  test('the intro can be replayed after setup', () {
    expect(appRedirect(setUp, introSeen, AppRoutes.intro), isNull);
    expect(appRedirect(setUp, introNew, AppRoutes.intro), isNull);
  });
}
