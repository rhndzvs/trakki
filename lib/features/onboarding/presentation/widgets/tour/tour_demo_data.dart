import '../../../../../core/money/money.dart';
import '../../../../../domain/models/allocation.dart';
import '../../../../../domain/models/category.dart';
import '../../../../../domain/templates/starter_template.dart';
import '../../../../../domain/templates/starter_templates.dart';

/// One category line in the tour's plan demo.
class TourDemoLine {
  const TourDemoLine({
    required this.category,
    required this.amount,
    required this.shareBasisPoints,
  });

  /// Built from the With family template, so names, icons, and colors match
  /// what the user gets if they pick it.
  final Category category;
  final Money amount;

  /// [amount] as basis points of [TourDemoData.income].
  final int shareBasisPoints;
}

/// The fixed, illustrative numbers the intro tour shows. Nothing here is the
/// user's data. The plan is the With family template (PRD 6.5) on ₱14,000.00
/// of income, which leaves nothing unallocated.
abstract final class TourDemoData {
  static const Money income = Money(1400000);

  /// The Lunch expense on the track demo.
  static const Money lunch = Money(35000);
  static const String lunchNote = 'Lunch';

  /// The savings deposit on the track demo.
  static const Money deposit = Money(50000);

  static final List<TourDemoLine> plan = [
    for (final (i, template) in StarterTemplates.withFamily.categories.indexed)
      _line(i, template),
  ];

  static TourDemoLine _line(int index, TemplateCategory template) {
    final amount = switch (template.allocationMode) {
      AllocationMode.fixed => Money(template.allocationValue),
      AllocationMode.percent => income.percent(template.allocationValue),
    };
    return TourDemoLine(
      category: Category(
        id: 'tour-$index',
        name: template.name,
        kind: template.kind,
        iconKey: template.iconKey,
        colorKey: template.colorKey,
        sortOrder: index,
        archived: false,
        unitRate: template.unitRate,
        unitLabel: template.unitLabel,
      ),
      amount: amount,
      shareBasisPoints: amount.basisPointsOf(income),
    );
  }

  /// The spending line the track demo logs Lunch in.
  static TourDemoLine get wants => plan.firstWhere(
    (line) =>
        line.category.kind == CategoryKind.spending &&
        line.category.name == 'Wants',
  );

  /// The line the track demo's deposit goes to. Nothing is left over, so its
  /// amount is the whole savings target.
  static TourDemoLine get savings =>
      plan.firstWhere((line) => line.category.kind == CategoryKind.savings);
}
