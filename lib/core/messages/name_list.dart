/// Category names in a sentence: `Wants`, `Wants and Family Support`,
/// `Savings, Wants or Family Support`. Names are shown exactly as typed.
String nameList(List<String> names, {String joiner = 'and'}) {
  if (names.length <= 1) return names.join();
  return '${names.sublist(0, names.length - 1).join(', ')} $joiner '
      '${names.last}';
}
