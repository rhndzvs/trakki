import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_formatter.dart';

/// The only way to show money on screen. Formats through [MoneyFormatter]
/// and uses tabular figures so amounts line up in lists.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.money, {
    super.key,
    this.style = AppTextStyles.bodyStrong,
    this.color,
    this.formatter = const MoneyFormatter(),
    this.textAlign,
    this.signed = false,
  });

  final Money money;

  /// Shows a `+` before positive amounts as well as the `-` before
  /// negative ones, so the direction is in the text, not only the color.
  final bool signed;

  /// One of the [AppTextStyles] tokens. Amounts use `bodyStrong` or larger.
  final TextStyle style;

  /// Overrides the style's color, for example a status color.
  final Color? color;

  final MoneyFormatter formatter;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final resolved = AppTextStyles.money(style);
    return Text(
      signed ? formatter.formatSigned(money) : formatter.format(money),
      style: color == null ? resolved : resolved.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      textAlign: textAlign,
    );
  }
}
