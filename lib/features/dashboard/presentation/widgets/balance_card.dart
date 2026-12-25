import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_gradients.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/balance.dart';
import '../../../../domain/models/budget_period.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// Today's period's balance, with its income and expenses (PRD 6.12). It
/// never follows the range on Insights.
///
/// Everything on it is full-strength `onPrimary`: status colors and faded
/// text are too hard to read on the pink gradient.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.balance,
    required this.period,
    required this.formatter,
    super.key,
  });

  final Balance balance;

  /// Today's period, named on the card.
  final BudgetPeriod period;
  final MoneyFormatter formatter;

  static const String title = 'Balance';
  static const String incomeLabel = 'Income';
  static const String expensesLabel = 'Expenses';

  /// What screen readers hear for the warning icon.
  static const String belowZeroLabel = 'Below zero';

  @override
  Widget build(BuildContext context) => AppCard(
    prominent: true,
    padding: EdgeInsets.zero,
    child: BalanceCardLayout(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.textStyles.title.copyWith(
                color: context.colors.onPrimary,
              ),
            ),
          ),
          Text(
            DateFormatter.range(period.start, period.end),
            style: context.textStyles.bodySmall.copyWith(
              color: context.colors.onPrimary,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Headline(balance: balance, formatter: formatter),
          const SizedBox(height: AppSpacing.lg),
          _Figures(
            formatter: formatter,
            income: _Figure(
              icon: AppIcons.coins,
              label: incomeLabel,
              money: balance.income,
              formatter: formatter,
            ),
            expenses: _Figure(
              icon: AppIcons.receipt,
              label: expensesLabel,
              money: balance.expenses,
              formatter: formatter,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Keeps the card's light corner clear of content. [header] never enters
/// the right third, and [body] starts below it, so the corner between them
/// is always empty. It grows with the header at large text.
class BalanceCardLayout extends StatelessWidget {
  const BalanceCardLayout({
    required this.header,
    required this.body,
    super.key,
  });

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        painter: const _ShinePainter(),
        child: Row(
          children: [
            Expanded(
              flex: AppGradients.textFlex,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.cardPadding,
                  top: AppSpacing.cardPadding,
                  bottom: AppSpacing.sm,
                ),
                child: header,
              ),
            ),
            const Spacer(flex: AppGradients.cornerFlex),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.cardPadding,
          right: AppSpacing.cardPadding,
          bottom: AppSpacing.cardPadding,
        ),
        child: body,
      ),
    ],
  );
}

/// The light pink and the streak, in the header's empty right third. Both
/// fade to nothing at its left and bottom edges.
class _ShinePainter extends CustomPainter {
  const _ShinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const parts = AppGradients.textFlex + AppGradients.cornerFlex;
    final corner = Rect.fromLTRB(
      size.width * AppGradients.textFlex / parts,
      0,
      size.width,
      size.height,
    );
    void fill(LinearGradient gradient, [BlendMode mode = BlendMode.srcOver]) =>
        canvas.drawRect(
          corner,
          Paint()
            ..shader = gradient.createShader(corner)
            ..blendMode = mode,
        );

    canvas.saveLayer(corner, Paint());
    fill(AppGradients.light);
    fill(AppGradients.streak);
    fill(AppGradients.fadeLeft, BlendMode.dstIn);
    fill(AppGradients.fadeDown, BlendMode.dstIn);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShinePainter oldDelegate) => false;
}

class _Headline extends StatelessWidget {
  const _Headline({required this.balance, required this.formatter});

  final Balance balance;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: _ShrinkToFit(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (balance.isBelowZero) ...[
            AppIcon(
              AppIcons.warningOctagon,
              size: AppIconSize.large,
              color: context.colors.onPrimary,
              semanticLabel: BalanceCard.belowZeroLabel,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          MoneyText(
            balance.amount,
            formatter: formatter,
            style: context.textStyles.display,
            color: context.colors.onPrimary,
          ),
        ],
      ),
    ),
  );
}

/// Income and expenses side by side, or stacked when either does not fit
/// in half the card (large text, large amounts).
class _Figures extends StatelessWidget {
  const _Figures({
    required this.income,
    required this.expenses,
    required this.formatter,
  });

  final _Figure income;
  final _Figure expenses;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final half = (constraints.maxWidth - AppSpacing.md) / 2;
      final widest = math.max(income.width(context), expenses.width(context));
      if (widest <= half) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: income),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: expenses),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          income,
          const SizedBox(height: AppSpacing.md),
          expenses,
        ],
      );
    },
  );
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.label,
    required this.money,
    required this.formatter,
  });

  final IconData icon;
  final String label;
  final Money money;
  final MoneyFormatter formatter;

  static TextStyle _labelStyle(BuildContext context) =>
      context.textStyles.bodySmall;
  static TextStyle _amountStyle(BuildContext context) =>
      context.textStyles.title;

  /// The room it needs at the user's text size to show everything unshrunk.
  double width(BuildContext context) => math.max(
    AppIconSize.inline +
        AppSpacing.sm +
        _textWidth(context, label, _labelStyle(context)),
    _textWidth(
      context,
      formatter.format(money),
      AppTextStyles.money(_amountStyle(context)),
    ),
  );

  static double _textWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ShrinkToFit(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                icon,
                size: AppIconSize.inline,
                color: context.colors.onPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: _labelStyle(context)
                    .copyWith(color: context.colors.onPrimary),
                maxLines: 1,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        _ShrinkToFit(
          child: MoneyText(
            money,
            formatter: formatter,
            style: _amountStyle(context),
            color: context.colors.onPrimary,
          ),
        ),
      ],
    ),
  );
}

/// Shrinks instead of being cut off: these amounts must always be whole.
class _ShrinkToFit extends StatelessWidget {
  const _ShrinkToFit({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}
