import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/money/money.dart';

part 'transaction.freezed.dart';

enum TransactionType { income, expense }

/// One logged income or expense.
@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required TransactionType type,

    /// Always positive. [type] gives the direction.
    required Money amount,

    /// Calendar day only (`DateTime.utc(y, m, d)`). Decides the period.
    required DateTime occurredOn,

    /// Required for expenses, null for income.
    String? categoryId,

    /// Optional, income only.
    String? incomeSourceId,
    String? note,
  }) = _Transaction;
}
