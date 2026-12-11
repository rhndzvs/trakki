import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plan/clock.dart';
import '../../domain/plan/id_generator.dart';
import '../ids/system_clock.dart';
import '../ids/uuid_generator.dart';

/// The time for timestamps and "today". Tests override it with a fixed
/// clock; widgets never read the time themselves.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Ids for new records: UUID v4 strings.
final idGeneratorProvider = Provider<IdGenerator>((ref) => UuidV4Generator());
