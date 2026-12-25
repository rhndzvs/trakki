import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/currencies.dart';
import '../../../../data/providers.dart';
import '../../../../shared/widgets/cards/currency_tile.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/warning_banner.dart';
import '../../../../shared/widgets/navigation/app_bottom_sheet.dart';

/// Picks the currency. Only the symbol changes; amounts stay as they are.
class CurrencySheet extends ConsumerStatefulWidget {
  const CurrencySheet({super.key});

  static const String note =
      'Changing the currency only changes the symbol. Amounts are not '
      'converted.';

  static Future<void> open(BuildContext context) async {
    final message = await AppBottomSheet.showBody<String>(
      context: context,
      builder: (_) => const CurrencySheet(),
    );
    if (message != null && context.mounted) {
      AppSnackbar.show(context, message);
    }
  }

  @override
  ConsumerState<CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends ConsumerState<CurrencySheet> {
  bool _failed = false;

  Future<void> _pick(Currency currency) async {
    try {
      await ref
          .read(settingsRepositoryProvider)
          .update(currencyCode: currency.code);
      if (mounted) {
        AppBottomSheet.close(context, 'Currency set to ${currency.code}');
      }
    } on Object catch (error) {
      debugPrint('Saving the currency failed: $error');
      if (mounted) {
        setState(() => _failed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(settingsStreamProvider).value?.currencyCode;
    return AppSheetBody(
      title: 'Currency',
      // Pinned, because the list is longer than the screen.
      footer: _failed
          ? const WarningBanner(
              message: "We couldn't save that. Please try again.",
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            CurrencySheet.note,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final currency in Currencies.all) ...[
            CurrencyTile(
              currency: currency,
              selected: currency.code == current,
              onTap: () => _pick(currency),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
