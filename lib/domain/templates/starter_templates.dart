import '../../core/money/money.dart';
import '../models/allocation.dart';
import '../models/category.dart';
import '../models/category_style_keys.dart';
import 'starter_template.dart';

/// The v1 templates from PRD.md section 6.1.
abstract final class StarterTemplates {
  static const StarterTemplate blank = StarterTemplate(
    id: 'blank',
    name: 'Blank',
    categories: [],
  );

  static const StarterTemplate fiftyThirtyTwenty = StarterTemplate(
    id: 'fifty_thirty_twenty',
    name: '50/30/20',
    categories: [
      TemplateCategory(
        name: 'Needs',
        kind: CategoryKind.spending,
        iconKey: CategoryIconKeys.house,
        colorKey: CategoryColorKeys.teal,
        allocationMode: AllocationMode.percent,
        allocationValue: 5000,
      ),
      TemplateCategory(
        name: 'Wants',
        kind: CategoryKind.spending,
        iconKey: CategoryIconKeys.shoppingBag,
        colorKey: CategoryColorKeys.lilac,
        allocationMode: AllocationMode.percent,
        allocationValue: 3000,
      ),
      TemplateCategory(
        name: 'Savings',
        kind: CategoryKind.savings,
        iconKey: CategoryIconKeys.piggyBank,
        colorKey: CategoryColorKeys.pink,
        allocationMode: AllocationMode.percent,
        allocationValue: 2000,
      ),
    ],
  );

  /// The original internship setup (PRD.md section 6.5). Savings also gets
  /// whatever is unallocated, through the period budget flag (default on).
  static const StarterTemplate intern = StarterTemplate(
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

  static const List<StarterTemplate> all = [blank, fiftyThirtyTwenty, intern];
}
