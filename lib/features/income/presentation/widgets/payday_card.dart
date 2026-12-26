import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/providers.dart';
import '../../../../domain/calculators/payday_schedule.dart';
import '../../../../domain/usecases/payday_actions.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/money_text.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../transactions/presentation/widgets/pay_sheet.dart';
import '../providers/payday_providers.dart';

/// Home's "Did your pay arrive?" cards (PRD 6.18), oldest payday first: two,
/// then a button for the rest.
class PaydayCards extends StatefulWidget {
  const PaydayCards({required this.waiting, required this.view, super.key});

  /// Not empty.
  final List<Payday> waiting;
  final PaydayView view;

  static const int shownAtFirst = 2;

  static String showMoreLabel(int count) => 'Show $count more';

  @override
  State<PaydayCards> createState() => _PaydayCardsState();
}

class _PaydayCardsState extends State<PaydayCards> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final waiting = widget.waiting;
    final shown = _showAll
        ? waiting
        : waiting.take(PaydayCards.shownAtFirst).toList();
    final hidden = waiting.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, payday) in shown.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.cardGap),
          PaydayCard(
            key: ValueKey((payday.source.id, payday.date)),
            payday: payday,
            view: widget.view,
          ),
        ],
        if (hidden > 0)
          AppButton(
            label: PaydayCards.showMoreLabel(hidden),
            variant: AppButtonVariant.text,
            onPressed: () => setState(() => _showAll = true),
          ),
      ],
    );
  }
}

class PaydayCard extends ConsumerStatefulWidget {
  const PaydayCard({required this.payday, required this.view, super.key});

  final Payday payday;
  final PaydayView view;

  static const String receivedLabel = 'Received';
  static const String notYetLabel = 'Not yet';
  static const String receivedMessage = 'Pay received';
  static const String noAccount = 'No account';
  static const String noAmount = 'No workdays entered yet';

  @override
  ConsumerState<PaydayCard> createState() => _PaydayCardState();
}

class _PaydayCardState extends ConsumerState<PaydayCard> {
  bool _saving = false;

  /// What one tap saves, or null when the user has to decide something
  /// first: the amount, the account, or whether it already has this pay.
  PayDraft? get _ready {
    final PaydayCard(:payday, :view) = widget;
    final amount = payday.expected;
    final account = view.accountById(payday.source.accountId);
    final usable = account != null && !account.archived;
    if (amount == null ||
        (usable
            ? view.mayAlreadyInclude(account, payday.date)
            : view.accountChoices().isNotEmpty)) {
      return null;
    }
    return PayDraft(
      incomeSourceId: payday.source.id,
      payday: payday.date,
      amount: amount,
      occurredOn: payday.date,
      accountId: usable ? account.id : null,
    );
  }

  void _openSheet() => PaySheet.open(context, payday: widget.payday);

  void _received() {
    final draft = _ready;
    if (draft == null) {
      _openSheet();
      return;
    }
    _run(
      () => ref.read(paydayActionsProvider).receive(draft),
      PaydayCard.receivedMessage,
    );
  }

  void _notYet() => _run(
    () => ref
        .read(paydayActionsProvider)
        .notYet(widget.payday.source.id, widget.payday.date),
    null,
  );

  Future<void> _run(Future<void> Function() action, String? done) async {
    // The card is gone by the time the save returns.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await action();
      if (done != null) {
        AppSnackbar.showOn(messenger, done);
      }
    } on Object catch (error) {
      debugPrint('Saving the payday failed: $error');
      AppSnackbar.showOn(messenger, "We couldn't save that. Please try again.");
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String get _accountText {
    final account = widget.view.accountById(widget.payday.source.accountId);
    return switch (account) {
      null => PaydayCard.noAccount,
      _ when account.archived => '${account.name} is archived',
      _ => 'To ${account.name}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final PaydayCard(:payday, :view) = widget;
    final styles = context.textStyles;
    final overlay = context.colors.pressedOverlay;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Only this part opens the sheet: the card has buttons of its own.
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: _saving ? null : _openSheet,
                splashColor: overlay,
                highlightColor: overlay,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              payday.source.name,
                              style: styles.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Payday ${DateFormatter.day(payday.date)}',
                              style: styles.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            if (payday.expected case final amount?)
                              MoneyText(
                                amount,
                                formatter: view.formatter,
                                style: styles.headline,
                              )
                            else
                              Text(
                                PaydayCard.noAmount,
                                style: styles.bodyStrong,
                              ),
                            Text(_accountText, style: styles.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppIcon(
                        AppIcons.caretRight,
                        size: AppIconSize.inline,
                        color: context.colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding,
              0,
              AppSpacing.cardPadding,
              AppSpacing.cardPadding,
            ),
            // Side by side, or stacked when large text does not fit.
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: AppSpacing.sm,
              overflowSpacing: AppSpacing.sm,
              children: [
                AppButton(
                  label: PaydayCard.notYetLabel,
                  variant: AppButtonVariant.tonal,
                  onPressed: _saving ? null : _notYet,
                ),
                AppButton(
                  label: PaydayCard.receivedLabel,
                  onPressed: _saving ? null : _received,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
