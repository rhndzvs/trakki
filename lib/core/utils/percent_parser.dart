/// Turns typed percent text into basis points (30% = 3000) and back, with
/// integer math only.
abstract final class PercentParser {
  static const int maxBasisPoints = 10000;

  static final RegExp _pattern = RegExp(r'^(\d{1,3})(?:\.(\d{0,2}))?$');

  /// `30` → 3000, `30.5` → 3050, `30.25` → 3025. Null when empty, not a
  /// number, more than two decimals, or above 100.
  static int? tryParse(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) {
      return null;
    }
    final whole = int.parse(match.group(1)!);
    final decimals = (match.group(2) ?? '').padRight(2, '0');
    final basisPoints = whole * 100 + int.parse(decimals);
    return basisPoints > maxBasisPoints ? null : basisPoints;
  }

  /// 3000 → `30`, 3050 → `30.5`, 3025 → `30.25`. Easy to edit, no `%`.
  static String format(int basisPoints) {
    final whole = basisPoints ~/ 100;
    final rest = basisPoints % 100;
    if (rest == 0) {
      return '$whole';
    }
    final decimals = rest.toString().padLeft(2, '0');
    return '$whole.${decimals.endsWith('0') ? decimals[0] : decimals}';
  }
}
