import '../../domain/plan/clock.dart';

/// The device clock. Tests inject a fixed clock instead.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
