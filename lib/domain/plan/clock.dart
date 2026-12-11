import '../calendar.dart';

/// The current time. Injected, so tests and "today" never depend on the
/// real clock. Widgets never read the time themselves.
abstract interface class Clock {
  DateTime now();
}

extension ClockReadings on Clock {
  /// UTC epoch milliseconds, the format of every stored timestamp.
  int get nowMillis => now().toUtc().millisecondsSinceEpoch;

  /// Today's calendar date on this device, with no time part.
  DateTime get today => dateOnly(now());
}
