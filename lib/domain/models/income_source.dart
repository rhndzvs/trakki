import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/money/money.dart';

part 'income_source.freezed.dart';

enum PayModel {
  /// The same amount every period.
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

    /// Amount per period for [PayModel.fixed], daily rate for
    /// [PayModel.perDay].
    required Money amount,
    required bool archived,

    /// The first period (`YYYY-MM`) the source earns in.
    required String startsInPeriod,

    /// The last period it earns in. Set when archived, null while active.
    String? endsInPeriod,
  }) = _IncomeSource;

  const IncomeSource._();

  /// Whether [periodKey] is inside the source's first and last period.
  /// Keys are `YYYY-MM`, so comparing the text compares the months.
  bool covers(String periodKey) =>
      startsInPeriod.compareTo(periodKey) <= 0 &&
      (endsInPeriod == null || periodKey.compareTo(endsInPeriod!) <= 0);
}
