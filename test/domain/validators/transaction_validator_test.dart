import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/account.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/transaction.dart';
import 'package:trakki/domain/validators/transaction_validator.dart';

import '../calculators/test_fixtures.dart';

void main() {
  final today = day(2026, 11, 20);
  final wants = category('wants');
  final commute = category(
    'commute',
    kind: CategoryKind.rateQuantity,
    unitRate: const Money(22000),
  );
  final oldOne = category('old', archived: true);

  TransactionValidationError? expenseIn(
    Category? c, {
    String? categoryId,
    String? keep,
    DateTime? on,
    String? note,
  }) => TransactionValidator.check(
    type: TransactionType.expense,
    amount: const Money(100),
    categoryId: categoryId ?? c?.id ?? 'missing',
    category: c,
    checkCategory: true,
    occurredOn: on ?? today,
    today: today,
    note: note,
    keepCategoryId: keep,
  );

  test('a normal expense is valid', () {
    expect(expenseIn(wants), isNull);
  });

  test('an expense cannot use a rate × quantity category', () {
    expect(expenseIn(commute), TransactionValidationError.rateQuantityCategory);
  });

  test('archived categories cannot be chosen, but an edit may keep one', () {
    expect(expenseIn(oldOne), TransactionValidationError.archivedCategory);
    expect(expenseIn(oldOne, keep: 'old'), isNull);
    expect(
      expenseIn(oldOne, keep: 'wants'),
      TransactionValidationError.archivedCategory,
    );
  });

  test('a category that is missing or does not match is not found', () {
    expect(expenseIn(null), TransactionValidationError.categoryNotFound);
    expect(
      expenseIn(wants, categoryId: 'other'),
      TransactionValidationError.categoryNotFound,
    );
  });

  test('today is allowed, tomorrow is not', () {
    expect(expenseIn(wants, on: today), isNull);
    expect(
      expenseIn(wants, on: day(2026, 11, 21)),
      TransactionValidationError.futureDate,
    );
  });

  test('the note may have up to 200 characters', () {
    expect(expenseIn(wants, note: 'a' * 200), isNull);
    expect(
      expenseIn(wants, note: 'a' * 201),
      TransactionValidationError.noteTooLong,
    );
    // Spaces around the note are trimmed before saving, so they do not
    // count.
    expect(expenseIn(wants, note: '  ${'a' * 200}  '), isNull);
  });

  test('income needs no category and is checked for date and note', () {
    TransactionValidationError? incomeOn(DateTime on) =>
        TransactionValidator.check(
          type: TransactionType.income,
          amount: const Money(100),
          categoryId: null,
          checkCategory: true,
          occurredOn: on,
          today: today,
        );
    expect(incomeOn(today), isNull);
    expect(incomeOn(day(2026, 12, 1)), TransactionValidationError.futureDate);
  });

  group('account', () {
    final savings = category('savings', kind: CategoryKind.savings);
    TransactionValidationError? checkWith(
      Account? found, {
      String? id = 'Cash',
      Category? inCategory,
      String? keep,
    }) => TransactionValidator.check(
      type: TransactionType.expense,
      amount: const Money(100),
      categoryId: (inCategory ?? wants).id,
      category: inCategory ?? wants,
      checkCategory: true,
      accountId: id,
      account: found,
      keepAccountId: keep,
    );

    test('is optional, and an active one is valid', () {
      expect(checkWith(null, id: null), isNull);
      expect(checkWith(account('Cash', 0)), isNull);
    });

    test('must exist and be active, unless the transaction has it', () {
      final old = account('Cash', 0, archived: true);
      expect(checkWith(null), TransactionValidationError.accountNotFound);
      expect(checkWith(old), TransactionValidationError.archivedAccount);
      expect(checkWith(old, keep: 'Cash'), isNull);
    });

    test('is never on a savings deposit', () {
      expect(
        checkWith(account('Cash', 0), inCategory: savings),
        TransactionValidationError.savingsHasAccount,
      );
      expect(checkWith(null, id: null, inCategory: savings), isNull);
    });
  });

  test('the basic rules still come first', () {
    expect(
      TransactionValidator.check(
        type: TransactionType.expense,
        amount: Money.zero,
        categoryId: 'wants',
      ),
      TransactionValidationError.amountNotPositive,
    );
    expect(
      TransactionValidator.check(
        type: TransactionType.expense,
        amount: const Money(1),
        categoryId: null,
      ),
      TransactionValidationError.expenseNeedsCategory,
    );
  });
}
