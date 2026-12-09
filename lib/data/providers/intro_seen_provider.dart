import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repository_providers.dart';

/// Whether the intro slides have been seen or skipped on this device.
final introSeenProvider = StreamProvider<bool>(
  (ref) => ref.watch(appStateRepositoryProvider).watchIntroSeen(),
);
