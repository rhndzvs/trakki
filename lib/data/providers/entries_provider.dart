import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entry.dart';
import 'repository_providers.dart';

/// Every entry, grouped by month id.
final entriesByMonthProvider = StreamProvider<Map<int, List<Entry>>>(
  (ref) => ref.watch(entryRepositoryProvider).watchByMonth(),
);
