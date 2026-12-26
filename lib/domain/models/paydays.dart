/// The days of the month an income source is paid on: none, one, or two.
class Paydays {
  const Paydays.once(int day) : first = day, second = null;

  const Paydays.twice(int this.first, int this.second);

  const Paydays._(this.first, this.second);

  /// From the saved columns.
  const Paydays.fromDays(this.first, this.second);

  /// No set date: the app never asks about the pay.
  static const Paydays none = Paydays._(null, null);

  static const int minDay = 1;

  /// A day past the end of a month means its last day.
  static const int maxDay = 31;

  /// The first of two days stops here. From 28 on, both could fall on the
  /// last day of February.
  static const int maxFirstOfTwo = 27;

  final int? first;

  /// Later in the month than [first]. Null with one payday.
  final int? second;

  bool get isSet => first != null;

  /// How many times a fixed amount is paid each month. Once without a set
  /// date.
  int get timesPaid => second == null ? 1 : 2;

  List<int> get days => [?first, ?second];

  @override
  bool operator ==(Object other) =>
      other is Paydays && other.first == first && other.second == second;

  @override
  int get hashCode => Object.hash(first, second);

  @override
  String toString() => 'Paydays(${days.join(', ')})';
}

/// What the user said about a payday that was not received: "Not yet", or
/// "Skip this payday".
class PaydayAnswer {
  const PaydayAnswer({
    required this.id,
    required this.incomeSourceId,
    required this.payday,
    this.hiddenOn,
    this.skipped = false,
  });

  final String id;
  final String incomeSourceId;

  /// Calendar day only (`DateOnly`).
  final DateTime payday;

  /// The day "Not yet" was tapped. The app asks again the next day.
  final DateTime? hiddenOn;

  /// The app never asks about this payday again.
  final bool skipped;
}
