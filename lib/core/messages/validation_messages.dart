import '../../domain/plan/plan_domain.dart';
import 'name_list.dart';
import '../formatters/formatters.dart';

/// Plain-language text for input and settings problems, shown under fields
/// and in banners.
abstract final class ValidationMessages {
  static String money(InputError error) => switch (error) {
    InputError.empty => 'Enter an amount.',
    InputError.notANumber => 'Use numbers only, like 1500 or 1500.50.',
    InputError.negative => "Amounts can't be negative.",
    InputError.tooManyDecimals => 'Use at most 2 decimal places.',
    InputError.outOfRange => 'This amount is too large.',
    InputError.zero => 'Enter an amount above ₱0.00.',
  };

  static String percent(InputError error) => switch (error) {
    InputError.empty => 'Enter a percentage.',
    InputError.notANumber => 'Use numbers only, like 30 or 12.5.',
    InputError.negative => "A percentage can't be negative.",
    InputError.tooManyDecimals => 'Use at most 2 decimal places.',
    InputError.outOfRange => 'Use a value from 0 to 100.',
    InputError.zero => 'Enter a value above 0.',
  };

  /// [max] is the largest number of days allowed.
  static String days(InputError error, int max) => switch (error) {
    InputError.empty => 'Enter a number of days.',
    InputError.notANumber ||
    InputError.tooManyDecimals => 'Use a whole number of days, like 20.',
    InputError.negative => "Days can't be negative.",
    InputError.outOfRange || InputError.zero => 'Use a number from 0 to $max.',
  };

  static const fixFields =
      'Some details need fixing. Check the messages under the fields, then '
      'try again.';

  static const settingsNotSaved =
      "Couldn't save your settings. Nothing was changed. Try again.";

  /// [names] are the categories that take entries, in order.
  static String chooseCategory(List<String> names) =>
      'Choose ${nameList(names, joiner: 'or')}.';

  static const endBeforeStart =
      'The end date must be on or after the start date.';

  /// [basisPoints] is the total in hundredths of a percent.
  static String overAllocated(int basisPoints) =>
      'Allocations total ${Formatters.percent(basisPoints / 100)}. '
      'Reduce one category so the total is 100% or less.';
}
