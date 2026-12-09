import 'month_inputs.dart';
import 'month_span.dart';

/// A stored month: its identity plus the user's inputs for it.
class MonthRecord {
  const MonthRecord({
    required this.id,
    required this.year,
    required this.month,
    required this.inputs,
  });

  final int id;
  final int year;
  final int month;
  final MonthInputs inputs;

  String get key => monthKey(year, month);
}
