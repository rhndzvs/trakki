import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/budget_settings.dart';
import 'app_routes.dart';

/// Where to send the user, given the saved settings and the current path.
/// Returns null to stay put.
///
/// - While settings load (or fail to load): the loading screen.
/// - Before setup: always Setup.
/// - After setup: anywhere except Setup and the loading screen.
String? appRedirect(AsyncValue<BudgetSettings?> settings, String path) {
  if (!settings.hasValue) {
    return path == AppRoutes.loading ? null : AppRoutes.loading;
  }
  if (settings.requireValue == null) {
    return path == AppRoutes.setup ? null : AppRoutes.setup;
  }
  if (path == AppRoutes.setup || path == AppRoutes.loading) {
    return AppRoutes.home;
  }
  return null;
}
