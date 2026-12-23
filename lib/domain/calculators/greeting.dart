/// Home's greeting (PRD 6.13). Pure: the caller passes the phone's local
/// hour, so this never reads the clock.
abstract final class Greeting {
  static const int _morningStart = 5;
  static const int _afternoonStart = 12;
  static const int _eveningStart = 18;

  /// The greeting for [hour] (0 to 23). Evening runs past midnight, until
  /// 4:59.
  static String forHour(int hour) {
    if (hour >= _eveningStart || hour < _morningStart) {
      return 'Good evening';
    }
    return hour < _afternoonStart ? 'Good morning' : 'Good afternoon';
  }

  /// "Good morning, Ana!", or "Good morning!" without a [name].
  static String text({required DateTime localTime, String? name}) {
    final greeting = forHour(localTime.hour);
    return name == null ? '$greeting!' : '$greeting, $name!';
  }
}
