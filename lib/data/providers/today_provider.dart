import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plan/clock.dart';
import 'clock_provider.dart';

/// Today's date, from the injected clock. Tests override it to pin "the
/// current month".
final todayProvider = Provider<DateTime>(
  (ref) => ref.watch(clockProvider).today,
);
