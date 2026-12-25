import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderCustomPaint;
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_gradients.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/calculators/balance.dart';
import '../../../../domain/calculators/balance_change.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// Today's period's balance, how it changed since the period before, and
/// its income and expenses (PRD 6.12). It never follows the range on
/// Insights.
///
/// Text and icons right on the gradient are full-strength `onPrimary`:
/// status colors and faded text are too hard to read there.
class BalanceCard extends StatefulWidget {
  const BalanceCard({
    required this.balance,
    required this.change,
    required this.formatter,
    super.key,
  });

  final Balance balance;

  /// Null when the two periods cannot be compared, or nothing changed.
  final BalanceChange? change;
  final MoneyFormatter formatter;

  static const String title = 'Balance';
  static const String incomeLabel = 'Income';
  static const String expensesLabel = 'Expenses';

  /// What screen readers hear for the warning icon.
  static const String belowZeroLabel = 'Below zero';

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  // Everything the shine must stay clear of. Not the pill: it has its own
  // white background.
  final GlobalKey _title = GlobalKey();
  final GlobalKey _headline = GlobalKey();
  final _FigureKeys _income = _FigureKeys();
  final _FigureKeys _expenses = _FigureKeys();

  late final BalanceShinePainter _shine = BalanceShinePainter([
    _title,
    _headline,
    ..._income.all,
    ..._expenses.all,
  ]);

  @override
  Widget build(BuildContext context) {
    final BalanceCard(:balance, :change, :formatter) = widget;
    return AppCard(
      prominent: true,
      padding: EdgeInsets.zero,
      child: CustomPaint(
        painter: _shine,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  key: _title,
                  header: true,
                  child: Text(
                    BalanceCard.title,
                    style: context.textStyles.title.copyWith(
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _Headline(
                contentKey: _headline,
                balance: balance,
                formatter: formatter,
              ),
              if (balance.isBelowZero || change != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  // Its own announcement, not part of the heading.
                  child: Semantics(
                    container: true,
                    child: BalancePill(
                      balance: balance,
                      change: change,
                      formatter: formatter,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              _Figures(
                formatter: formatter,
                income: _Figure(
                  keys: _income,
                  icon: AppIcons.trendUp,
                  label: BalanceCard.incomeLabel,
                  money: balance.income,
                  formatter: formatter,
                ),
                expenses: _Figure(
                  keys: _expenses,
                  icon: AppIcons.trendDown,
                  label: BalanceCard.expensesLabel,
                  money: balance.expenses,
                  formatter: formatter,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The light pink and the streak in the card's top right corner. They reach
/// about half the card, or less when long amounts or large text come
/// closer: what is lighter than `primary` always ends before any of
/// [clearOf].
class BalanceShinePainter extends CustomPainter {
  const BalanceShinePainter(this.clearOf);

  /// Laid out before this paints, so their final places are known, after
  /// any shrinking to fit.
  final List<GlobalKey> clearOf;

  /// The light part's largest reach, as a share of the card's width.
  static const double _maxReach = 0.5;

  /// How far from the top right corner the light part reaches.
  double reach(Size size) {
    var nearest = size.width * _maxReach;
    for (final key in clearOf) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      final card = box == null ? null : _cardOf(box);
      if (box == null || card == null) {
        continue;
      }
      final corner = box.localToGlobal(
        box.size.topRight(Offset.zero),
        ancestor: card,
      );
      nearest = math.min(
        nearest,
        Offset(math.max(0, size.width - corner.dx), corner.dy).distance,
      );
    }
    // A pixel at the edge is a blend of both sides.
    return math.max(0, nearest - AppStroke.thin);
  }

  /// The box this painter draws on.
  RenderObject? _cardOf(RenderBox box) {
    RenderObject? node = box;
    while (node != null &&
        !(node is RenderCustomPaint && identical(node.painter, this))) {
      node = node.parent;
    }
    return node;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final light = reach(size);
    if (light == 0) {
      return;
    }
    final card = Offset.zero & size;
    final corner = card.topRight;
    void fill(Gradient gradient, Rect area, [BlendMode? mode]) =>
        canvas.drawRect(
          card,
          Paint()
            ..shader = gradient.createShader(area)
            ..blendMode = mode ?? BlendMode.srcOver,
        );

    fill(AppGradients.glow, AppGradients.glowSquare(corner, light));
    final streak = AppGradients.streakSquare(corner, light);
    canvas.saveLayer(card, Paint());
    fill(AppGradients.streak, streak);
    fill(AppGradients.streakMask, streak, BlendMode.dstIn);
    canvas.restore();
  }

  // When the content moves, its layout already repaints the card.
  @override
  bool shouldRepaint(BalanceShinePainter oldDelegate) => false;
}

/// Under the amount: by how much the balance is below zero, or else its
/// change since the period before. White in both themes, like the text on
/// the card, so its own text is `primary` in both.
class BalancePill extends StatelessWidget {
  const BalancePill({
    required this.balance,
    required this.change,
    required this.formatter,
    super.key,
  });

  final Balance balance;
  final BalanceChange? change;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final String text;
    String? spoken;
    if (balance.isBelowZero) {
      text = 'Over by ${formatter.format(-balance.amount)}';
    } else {
      final change = this.change!;
      final amount = change.amount;
      final than = change.previous.startDay == 1
          ? DateFormatter.monthName(change.previous.start)
          : 'last period';
      final rest = '${formatter.format(change.isUp ? amount : -amount)} '
          'vs $than';
      text = '${change.isUp ? '▲' : '▼'} $rest';
      // Not every screen reader says the triangles, or says them clearly.
      spoken = '${change.isUp ? 'Up' : 'Down'} $rest';
    }
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.xl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.colors.onPrimary,
        borderRadius: AppRadius.fullAll,
      ),
      child: _ShrinkToFit(
        child: Text(
          text,
          semanticsLabel: spoken,
          style: context.textStyles.label.copyWith(
            color: context.colors.primary,
          ),
          maxLines: 1,
          textHeightBehavior: AppTextStyles.labelHeightBehavior,
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.contentKey,
    required this.balance,
    required this.formatter,
  });

  final GlobalKey contentKey;
  final Balance balance;
  final MoneyFormatter formatter;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: _ShrinkToFit(
      child: Row(
        key: contentKey,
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

/// Income and expenses side by side with a faint line between them, or
/// stacked when either does not fit in half the card (large text, large
/// amounts).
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
      const between = 2 * AppSpacing.md + AppStroke.hairline;
      final half = (constraints.maxWidth - between) / 2;
      final widest = math.max(income.width(context), expenses.width(context));
      if (widest <= half) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: income),
              const SizedBox(width: AppSpacing.md),
              ColoredBox(
                color: context.colors.dividerOnPrimary,
                child: const SizedBox(width: AppStroke.hairline),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: expenses),
            ],
          ),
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

/// The label row and the amount of one figure.
class _FigureKeys {
  final GlobalKey label = GlobalKey();
  final GlobalKey amount = GlobalKey();

  List<GlobalKey> get all => [label, amount];
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.keys,
    required this.icon,
    required this.label,
    required this.money,
    required this.formatter,
  });

  final _FigureKeys keys;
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
            key: keys.label,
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
            key: keys.amount,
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
