import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/budget_settings.dart';
import 'app_routes.dart';

/// Where to send the user, given the saved settings, whether the intro has
/// been seen, and the current path. Returns null to stay put.
///
/// - While either loads (or fails to load): the loading screen.
/// - Before setup: the intro until it is seen or skipped, then Setup.
///   Setup can open the intro again on top of itself.
/// - Once setup is done the intro is never forced, so people who already
///   have data skip it. It can still be opened again from Settings.
/// - Finishing setup saves the settings while Setup is on screen, which
///   moves on to the welcome screen.
String? appRedirect(
  AsyncValue<BudgetSettings?> settings,
  AsyncValue<bool> introSeen,
  String path,
) {
  if (!settings.hasValue || !introSeen.hasValue) {
    return path == AppRoutes.loading ? null : AppRoutes.loading;
  }
  if (settings.requireValue == null) {
    final target = introSeen.requireValue ? AppRoutes.setup : AppRoutes.intro;
    // Setup can reopen the intro on top of itself.
    final reopened = target == AppRoutes.setup && path == AppRoutes.setupIntro;
    return path == target || reopened ? null : target;
  }
  if (path == AppRoutes.setup) return AppRoutes.welcome;
  if (path == AppRoutes.loading) return AppRoutes.home;
  return null;
}
