import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

import '../models/profit_report.dart';
import 'surface_card.dart';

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

  /// Space before the first card.
  static const _gap = 12.0;

  final YearReport? report;
  final VoidCallback? onOpenInvestments;
  final VoidCallback? onOpenReturns;

  @override
  Widget build(BuildContext context) {
    final report = this.report;
    String money(double? value) => value == null ? '–' : formatMoney(value);
    final profit = profitColor(report?.profit ?? 0);
    final cards = [
      _TotalCard(
        title: 'Profit/Loss',
        value: money(report?.profit),
        icon: Icons.trending_up,
        color: profit,
      ),
      _TotalCard(
        title: 'Investments',
        value: money(report?.investment),
        icon: Icons.account_balance_wallet,
        color: Colors.orange,
        onTap: onOpenInvestments,
      ),
      _TotalCard(
        title: 'Returns',
        value: money(report?.returns),
        icon: Icons.attach_money,
        color: Colors.blue,
        onTap: onOpenReturns,
      ),
      _TotalCard(
        title: 'Profit/Loss %',
        value: report == null
            ? '–'
            : '${report.profitPercentage.toStringAsFixed(1)}%',
        icon: Icons.percent,
        color: profit,
      ),
    ];
    return ShaderMask(
      // Cards fade out while they scroll through the gap on the left
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Colors.transparent, Colors.black],
      ).createShader(Rect.fromLTWH(0, 0, _gap, bounds.height)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: _gap, right: 16),
        child: Row(children: [
          for (final (index, card) in cards.indexed) ...[
            if (index > 0) const SizedBox(width: 10),
            card,
          ],
        ]),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        onTap: onTap,
        tint: color,
        gap: 8,
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(title,
              style: TextStyle(
                  fontSize: 13, color: appColorsOf(context).secondaryText)),
          const SizedBox(width: 10),
          Text(value,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        ]),
      ),
    );
  }
}
