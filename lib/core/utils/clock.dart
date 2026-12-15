/// Returns the current time. Injected into repositories so tests can control
/// time instead of depending on the real clock.
typedef Clock = DateTime Function();

/// The real clock, always in UTC.
DateTime systemClock() => DateTime.now().toUtc();
