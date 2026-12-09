import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/budget_settings.dart';
import 'repository_providers.dart';

/// Saved settings; null before setup is completed.
final settingsProvider = StreamProvider<BudgetSettings?>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
