import '../models/allocation.dart';
import '../models/category.dart';
import '../models/category_style_keys.dart';
import 'starter_template.dart';

/// The v1 templates from PRD.md section 6.1.
abstract final class StarterTemplates {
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

  /// For people who also support their family (PRD.md section 6.5).
  static const StarterTemplate withFamily = StarterTemplate(
    id: 'with_family',
    name: 'With family',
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
        name: 'Family Support',
        kind: CategoryKind.spending,
        iconKey: CategoryIconKeys.heart,
        colorKey: CategoryColorKeys.peach,
        allocationMode: AllocationMode.percent,
        allocationValue: 2000,
      ),
      TemplateCategory(
        name: 'Wants',
        kind: CategoryKind.spending,
        iconKey: CategoryIconKeys.shoppingBag,
        colorKey: CategoryColorKeys.lilac,
        allocationMode: AllocationMode.percent,
        allocationValue: 1500,
      ),
      TemplateCategory(
        name: 'Savings',
        kind: CategoryKind.savings,
        iconKey: CategoryIconKeys.piggyBank,
        colorKey: CategoryColorKeys.pink,
        allocationMode: AllocationMode.percent,
        allocationValue: 1500,
      ),
    ],
  );

  static const StarterTemplate blank = StarterTemplate(
    id: 'blank',
    name: 'Blank',
    categories: [],
  );

  /// In the order setup shows them.
  static const List<StarterTemplate> all = [
    fiftyThirtyTwenty,
    withFamily,
    blank,
  ];
}
