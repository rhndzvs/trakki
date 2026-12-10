/// The parts of the settings that can be edited on their own.
enum SettingsTopic {
  dates('Internship dates'),
  dailyRate('Daily rate', 'Allowance'),
  commute('Commute'),
  split('Budget split');

  const SettingsTopic(this.title, [this._sectionTitle]);

  /// The row and page title in Settings.
  final String title;
  final String? _sectionTitle;

  /// The card title when every part is shown on one page.
  String get sectionTitle => _sectionTitle ?? title;
}
