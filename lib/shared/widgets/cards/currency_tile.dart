import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../core/money/currencies.dart';
import 'choice_tile.dart';

/// One currency in a pick-one list: flag, name, then "PHP · ₱".
///
/// Screen readers hear the name and the code. The flag is decoration, and
/// they often read a lone symbol wrong or not at all.
class CurrencyTile extends StatelessWidget {
  const CurrencyTile({
    required this.currency,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Currency currency;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceTile(
    leading: ExcludeSemantics(
      child: Text(currency.flag, style: context.textStyles.headline),
    ),
    title: currency.name,
    description: currency.codeAndSymbol,
    descriptionSemanticsLabel: currency.code,
    selected: selected,
    onTap: onTap,
  );
}
