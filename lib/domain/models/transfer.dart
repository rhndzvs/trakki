import '../../core/money/money.dart';

/// Money moved from one account to another. Never income, an expense, or
/// savings, so it is not a `Transaction`.
class Transfer {
  const Transfer({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.occurredOn,
    this.loggedAt,
  });

  final String id;
  final String fromAccountId;

  /// Never the same as [fromAccountId].
  final String toAccountId;

  /// Always positive.
  final Money amount;

  /// Calendar day only (`DateOnly`).
  final DateTime occurredOn;

  /// When it was saved. Orders the entries of one day in Activity.
  final DateTime? loggedAt;
}

/// What the user entered for a transfer. Null fields are not filled in yet.
class TransferDraft {
  const TransferDraft({
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.occurredOn,
  });

  final String? fromId;
  final String? toId;
  final Money? amount;

  /// Calendar day only (`DateOnly`).
  final DateTime occurredOn;
}
