import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/figure_cards.dart';
import 'package:flutter/material.dart';

import '../models/profit_report.dart';

/// Green for a profit, red for a loss.
Color profitColor(double profit) =>
    profit < 0 ? Colors.redAccent : Colors.green;

/// The four totals of one year in one row that scrolls sideways. Shows dashes
/// while [report] is null.
class TotalCards extends StatelessWidget {
  const TotalCards({
    super.key,
    required this.report,
    this.onOpenInvestments,
    this.onOpenReturns,
  });

  final YearReport? report;
  final VoidCallback? onOpenInvestments;
  final VoidCallback? onOpenReturns;

  @override
  Widget build(BuildContext context) {
    final report = this.report;
    String money(double? value) => value == null ? '–' : formatMoney(value);
    final profit = profitColor(report?.profit ?? 0);
    return FigureCards(startGap: 12, figures: [
      (
        title: context.texts.profitOrLoss,
        value: money(report?.profit),
        icon: Icons.trending_up,
        color: profit,
        onTap: null,
      ),
      (
        title: context.texts.investments,
        value: money(report?.investment),
        icon: Icons.account_balance_wallet,
        color: Colors.orange,
        onTap: onOpenInvestments,
      ),
      (
        title: context.texts.returns,
        value: money(report?.returns),
        icon: Icons.attach_money,
        color: Colors.blue,
        onTap: onOpenReturns,
      ),
      (
        title: context.texts.profitOrLossPercent,
        value: report == null
            ? '–'
            : '${report.profitPercentage.toStringAsFixed(1)}%',
        icon: Icons.percent,
        color: profit,
        onTap: null,
      ),
    ]);
  }
}
