import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/router.dart';

void main() {
  group('redirectFor', () {
    test('while settings load, everything waits on the startup screen', () {
      expect(
        redirectFor(onboardingDone: null, location: '/overview'),
        '/startup',
      );
      expect(redirectFor(onboardingDone: null, location: '/startup'), isNull);
    });

    test('before onboarding, everything goes to onboarding', () {
      for (final location in ['/startup', '/overview', '/settings']) {
        expect(
          redirectFor(onboardingDone: false, location: location),
          '/onboarding',
          reason: location,
        );
      }
      expect(
        redirectFor(onboardingDone: false, location: '/onboarding'),
        isNull,
      );
    });

    test('after onboarding, startup and onboarding go to the overview', () {
      expect(
        redirectFor(onboardingDone: true, location: '/startup'),
        '/overview',
      );
      expect(
        redirectFor(onboardingDone: true, location: '/onboarding'),
        '/overview',
      );
    });

    test('right after setup, everything goes to the all set screen', () {
      String? go(String location, {bool? done = true}) => redirectFor(
        onboardingDone: done,
        celebrating: true,
        location: location,
      );
      expect(go('/onboarding'), '/all-set');
      expect(go('/overview'), '/all-set');
      expect(go('/all-set'), isNull);
      // The flag is raised before the save, which must not move anything.
      expect(go('/onboarding', done: false), isNull);
      expect(go('/startup', done: null), isNull);
    });

    test('the all set screen goes Home once it is over, and never opens '
        'before setup is done', () {
      expect(
        redirectFor(onboardingDone: true, location: '/all-set'),
        '/overview',
      );
      expect(
        redirectFor(onboardingDone: false, location: '/all-set'),
        '/onboarding',
      );
    });

    test('after onboarding, tabs and Settings stay where they are', () {
      for (final location in [
        '/overview',
        '/budget',
        '/activity',
        '/insights',
        '/settings',
      ]) {
        expect(
          redirectFor(onboardingDone: true, location: location),
          isNull,
          reason: location,
        );
      }
    });
  });
}
