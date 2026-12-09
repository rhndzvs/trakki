/// The setup steps, in order, with the question each one asks.
enum SetupStep {
  dates(
    'When is your internship?',
    'Trakki makes a budget for each calendar month in this period. You can '
        'change any of this later.',
  ),
  dailyRate(
    "What's your daily rate?",
    'What you get for each day you work. Trakki multiplies it by the '
        "weekdays in each month to work out that month's allowance.",
  ),
  commute(
    'How much is your commute?',
    'Commute money is set aside before anything else, up to a monthly '
        'limit.',
  ),
  split('How do you want to share the rest?', null),
  review(
    'Check your plan',
    'Tap Edit to change anything. You can also change all of this later in '
        'Settings.',
  );

  const SetupStep(this.question, this.description);

  final String question;
  final String? description;

  bool get isFirst => index == 0;
  bool get isLast => index == values.length - 1;
}
