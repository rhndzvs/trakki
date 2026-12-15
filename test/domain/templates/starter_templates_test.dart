import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/category_style_keys.dart';
import 'package:trakki/domain/templates/starter_templates.dart';
import 'package:trakki/domain/validators/input_validators.dart';

void main() {
  for (final template in StarterTemplates.all) {
    group(template.name, () {
      test('uses only registered icon and color keys', () {
        for (final c in template.categories) {
          expect(CategoryIconKeys.all, contains(c.iconKey), reason: c.name);
          expect(CategoryColorKeys.all, contains(c.colorKey), reason: c.name);
        }
      });

      test('every allocation and name passes validation', () {
        for (final c in template.categories) {
          expect(InputValidators.name(c.name), isNull);
          expect(
            InputValidators.allocationValue(
              c.allocationMode,
              c.allocationValue,
            ),
            isNull,
            reason: c.name,
          );
        }
      });

      test('only rate × quantity categories have a unit rate', () {
        for (final c in template.categories) {
          final isRate = c.kind == CategoryKind.rateQuantity;
          expect(c.unitRate != null, isRate, reason: c.name);
          expect(c.unitLabel != null, isRate, reason: c.name);
        }
      });

      test('percent allocations do not exceed 100%', () {
        final total = template.categories
            .where((c) => c.allocationMode == AllocationMode.percent)
            .fold(0, (sum, c) => sum + c.allocationValue);
        expect(total, lessThanOrEqualTo(InputValidators.maxBasisPoints));
      });
    });
  }

  test('template ids are unique', () {
    final ids = StarterTemplates.all.map((t) => t.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
  });
}
