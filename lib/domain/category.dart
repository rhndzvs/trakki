/// The four budget categories. Names match DESIGN.md exactly.
enum BudgetCategory {
  commute('Commute'),
  savings('Savings'),
  wants('Wants'),
  familySupport('Family Support');

  const BudgetCategory(this.label);

  final String label;

  /// Categories the user records itemized entries for. Commute is always
  /// computed from onsite days, never typed.
  static const itemized = [savings, wants, familySupport];
}
