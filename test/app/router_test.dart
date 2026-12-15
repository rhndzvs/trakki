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

    test('after onboarding, tabs stay where they are', () {
      for (final location in [
        '/overview',
        '/budget',
        '/activity',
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
