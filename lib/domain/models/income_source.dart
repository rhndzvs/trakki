import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/money/money.dart';
import 'paydays.dart';

part 'income_source.freezed.dart';

enum PayModel {
  /// The same amount every payday.
  fixed,

  /// Daily rate × workdays entered for each period.
  perDay,
}

@freezed
abstract class IncomeSource with _$IncomeSource {
  const factory IncomeSource({
    required String id,
    required String name,
    required PayModel payModel,

    /// Amount per payday for [PayModel.fixed] (paid `paydays.timesPaid` times
    /// a period), daily rate for [PayModel.perDay].
    required Money amount,
    required bool archived,

    /// The first period (`YYYY-MM`) the source earns in.
    required String startsInPeriod,

    /// The last period it earns in. Set when archived, null while active.
    String? endsInPeriod,
    @Default(Paydays.none) Paydays paydays,

    /// Where the pay goes when it is received. Null means not chosen.
    String? accountId,

    /// The first day the app may ask about: when the paydays were set or
    /// changed, or the source was restored. Null without paydays.
    DateTime? paydaysFrom,
  }) = _IncomeSource;

  const IncomeSource._();

  /// Whether [periodKey] is inside the source's first and last period.
  /// Keys are `YYYY-MM`, so comparing the text compares the months.
  bool covers(String periodKey) =>
      startsInPeriod.compareTo(periodKey) <= 0 &&
      (endsInPeriod == null || periodKey.compareTo(endsInPeriod!) <= 0);
}
