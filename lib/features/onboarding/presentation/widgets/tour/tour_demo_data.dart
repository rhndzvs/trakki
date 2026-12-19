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

  /// Built from the Intern starter, so names, icons, and colors match what
  /// the user gets if they pick that template.
  final Category category;
  final Money amount;

  /// [amount] as basis points of [TourDemoData.income].
  final int shareBasisPoints;
}

/// The fixed, illustrative numbers the intro tour shows. Nothing here is the
/// user's data. The plan follows the PRD 6.5 reference case: the Intern
/// starter on ₱14,000.00 of income.
abstract final class TourDemoData {
  static const Money income = Money(1400000);

  /// The Lunch expense on the track demo.
  static const Money lunch = Money(35000);
  static const String lunchNote = 'Lunch';

  /// The savings deposit on the track demo.
  static const Money deposit = Money(50000);

  static final List<TourDemoLine> plan = [
    for (final (i, template) in StarterTemplates.intern.categories.indexed)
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

  static Money get allocated =>
      plan.fold(Money.zero, (sum, line) => sum + line.amount);

  /// Income not given to any category.
  static Money get unallocated => income - allocated;

  /// The spending line the track demo logs Lunch in.
  static TourDemoLine get wants => plan.firstWhere(
    (line) =>
        line.category.kind == CategoryKind.spending &&
        line.category.name == 'Wants',
  );

  /// The savings line, with the leftover added to its target (the switch is
  /// on by default).
  static TourDemoLine get savings =>
      plan.firstWhere((line) => line.category.kind == CategoryKind.savings);

  static Money get savingsTarget => savings.amount + unallocated;
}
