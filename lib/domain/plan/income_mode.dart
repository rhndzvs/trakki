/// How a month's income is worked out.
enum IncomeMode {
  /// A fixed amount per month, in full even in a partial first or last month.
  fixedMonthly,

  /// Daily rate × workdays.
  dailyRate,
}
