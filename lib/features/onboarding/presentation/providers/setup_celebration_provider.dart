import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';

/// Whether the "You're all set!" screen should show once setup is saved.
///
/// Kept in memory only, so a new app start always begins with false and the
/// screen never comes back. The router reads it together with the saved
/// `onboardingDone`.
final setupCelebrationProvider = NotifierProvider<SetupCelebration, bool>(
  SetupCelebration.new,
);

class SetupCelebration extends Notifier<bool> {
  @override
  bool build() {
    // A restored backup never celebrates.
    ref.watch(dataEpochProvider);
    return false;
  }

  /// Call before the save starts. The saved settings can reach the router
  /// before the save call returns, and Home would flash first.
  void start() => state = true;

  /// The save failed, or the user is going to Home.
  void end() => state = false;
}
