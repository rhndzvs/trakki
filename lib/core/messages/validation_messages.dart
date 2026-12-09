import '../../domain/domain.dart';
import '../formatters/formatters.dart';

/// Plain-language text for input and settings problems, shown under fields
/// and in banners.
abstract final class ValidationMessages {
  static String money(InputError error) => switch (error) {
    InputError.empty => 'Enter an amount.',
    InputError.notANumber => 'Use numbers only, like 1500 or 1500.50.',
    InputError.negative => "This amount can't be negative.",
    InputError.tooManyDecimals => 'Use at most 2 decimal places.',
    InputError.outOfRange => 'This amount is too large.',
  };

  static String percent(InputError error) => switch (error) {
    InputError.empty => 'Enter a percentage.',
    InputError.notANumber => 'Use numbers only, like 30 or 12.5.',
    InputError.negative => "A percentage can't be negative.",
    InputError.tooManyDecimals => 'Use at most 2 decimal places.',
    InputError.outOfRange => 'Use a value from 0 to 100.',
  };

  static const endBeforeStart =
      'The end date must be on or after the start date.';

  /// [basisPoints] is the total in hundredths of a percent.
  static String overAllocated(int basisPoints) =>
      'Allocations total ${Formatters.percent(basisPoints / 100)}. '
      'Reduce one category so the total is 100% or less.';
}
