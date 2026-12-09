import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/month_record.dart';
import 'repository_providers.dart';

/// All stored months, oldest first.
final monthsProvider = StreamProvider<List<MonthRecord>>(
  (ref) => ref.watch(monthRepositoryProvider).watchAll(),
);
