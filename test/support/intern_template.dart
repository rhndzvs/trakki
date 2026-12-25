import 'package:trakki/core/money/money.dart';
import 'package:trakki/domain/models/allocation.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/models/category_style_keys.dart';
import 'package:trakki/domain/templates/starter_template.dart';

/// The PRD 6.5 reference plan, for tests only. The app no longer offers it,
/// but it covers what the app's own templates do not: a per-unit category, a
/// fixed allocation, and leftover money. Savings also gets whatever is
/// unallocated, through the period budget flag (default on).
const StarterTemplate internTemplate = StarterTemplate(
  id: 'intern',
  name: 'Intern starter',
  categories: [
    TemplateCategory(
      name: 'Commute',
      kind: CategoryKind.rateQuantity,
      iconKey: CategoryIconKeys.bus,
      colorKey: CategoryColorKeys.sky,
      unitRate: Money(22000),
      unitLabel: 'onsite day',
      allocationMode: AllocationMode.fixed,
      allocationValue: 176000,
    ),
    TemplateCategory(
      name: 'Savings',
      kind: CategoryKind.savings,
      iconKey: CategoryIconKeys.piggyBank,
      colorKey: CategoryColorKeys.pink,
      allocationMode: AllocationMode.percent,
      allocationValue: 3000,
    ),
    TemplateCategory(
      name: 'Wants',
      kind: CategoryKind.spending,
      iconKey: CategoryIconKeys.shoppingBag,
      colorKey: CategoryColorKeys.lilac,
      allocationMode: AllocationMode.percent,
      allocationValue: 2000,
    ),
    TemplateCategory(
      name: 'Family Support',
      kind: CategoryKind.spending,
      iconKey: CategoryIconKeys.heart,
      colorKey: CategoryColorKeys.peach,
      allocationMode: AllocationMode.percent,
      allocationValue: 3000,
    ),
  ],
);
