import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/investment.dart';
import '../providers/investment_providers.dart';
import '../widgets/year_button.dart';
import 'add_investment_screen.dart';
import 'investment_detail_screen.dart';

/// The Investments tab: what was spent in one year, and what is still unpaid.
class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key, this.onDataChanged});

  /// Lets the dashboard refresh its own totals.
  final VoidCallback? onDataChanged;

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen>
    with AutomaticKeepAliveClientMixin {
  int _year = financialYearOf(DateTime.now());

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    refreshInvestments(ref);
    try {
      await ref.read(investmentsProvider(_year).future);
    } catch (_) {
      // the list shows the error
    }
  }

  Future<void> _add() async {
    final date = await Navigator.of(context).push<DateTime>(
        SlideFromRightRoute(page: AddInvestmentScreen(year: _year)));
    if (date == null || !mounted) return;
    setState(() => _year = financialYearOf(date));
    widget.onDataChanged?.call();
    showMessage(context, 'Investment saved');
  }

  Future<void> _open(Investment investment) async {
    final changed = await Navigator.of(context).push<bool>(SlideFromRightRoute(
        page: InvestmentDetailScreen(investment: investment)));
    if (changed == true && mounted) widget.onDataChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    final investments = ref.watch(investmentsProvider(_year));
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Investments',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        heroTag: 'add-investment',
        tooltip: 'Add investment',
        backgroundColor: colors.accent,
        onPressed: _add,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          children: [
            _chart(),
            Align(
              alignment: Alignment.centerLeft,
              child: YearButton(
                year: _year,
                onChanged: (year) => setState(() => _year = year),
              ),
            ),
            ...investments.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (error, _) => [
                StateMessage(
                  icon: Icons.cloud_off,
                  message: apiErrorText(error),
                  actionLabel: 'Try again',
                  onAction: _refresh,
                ),
              ],
              data: _content,
            ),
          ],
        ),
      ),
    );
  }

  /// Extra information: left out until loaded, and when nothing was spent.
  Widget _chart() {
    final years = ref.watch(yearlyInvestmentsProvider).valueOrNull ?? const [];
    if (years.every((year) => year.total == 0)) return const SizedBox.shrink();
    return CommonBarChart(
      isDark: Theme.of(context).brightness != Brightness.dark,
      chartBg: appColorsOf(context).card,
      labels: [for (final year in years) financialYearLabel(year.year)],
      values: [for (final year in years) year.total],
      legend1: 'Total investment',
      barColor: Colors.orange,
      barWidth: 18,
      height: 220,
    );
  }

  List<Widget> _content(List<Investment> investments) {
    if (investments.isEmpty) {
      return [
        StateMessage(
          icon: Icons.account_balance_wallet_outlined,
          message: 'Nothing recorded for ${financialYearLabel(_year)}.',
          actionLabel: 'Add investment',
          onAction: _add,
        ),
      ];
    }
    final newestFirst = [...investments]..sort((a, b) =>
        (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    return [
      _totals(investments),
      _byCrop(investments),
      for (final investment in newestFirst)
        _InvestmentCard(
          investment: investment,
          onTap: () => _open(investment),
        ),
    ];
  }

  Widget _totals(List<Investment> investments) {
    final colors = appColorsOf(context);
    final total = investments.fold<double>(0, (sum, i) => sum + i.amount);
    final unpaid = investments.fold<double>(0, (sum, i) => sum + i.unpaid);
    Widget figure(String label, double value, Color color) => Expanded(
          child: Column(children: [
            Text(label,
                style: TextStyle(fontSize: 12, color: colors.secondaryText)),
            const SizedBox(height: 2),
            FittedBox(
              child: Text(formatMoney(value),
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600, color: color)),
            ),
          ]),
        );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(children: [
        figure('Total', total, Colors.orange),
        figure('Paid', total - unpaid, Colors.green),
        figure('Unpaid', unpaid, Colors.redAccent),
      ]),
    );
  }

  /// Share of the year's spending per crop, largest first.
  Widget _byCrop(List<Investment> investments) {
    final colors = appColorsOf(context);
    final amounts = <String, double>{};
    for (final investment in investments) {
      final crop = investment.cropName ?? 'No crop';
      amounts[crop] = (amounts[crop] ?? 0) + investment.amount;
    }
    final total = amounts.values.fold<double>(0, (sum, value) => sum + value);
    if (amounts.length < 2 || total <= 0) return const SizedBox(height: 8);

    final largestFirst = amounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final style = TextStyle(fontSize: 13, color: colors.primaryText);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spending by crop',
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          for (final entry in largestFirst) ...[
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(entry.key, style: style)),
              Text(
                  '${formatMoney(entry.value)} · '
                  '${(entry.value / total * 100).round()}%',
                  style: style),
            ]),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: entry.value / total,
              color: Colors.orange,
              backgroundColor: colors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvestmentCard extends StatelessWidget {
  const _InvestmentCard({required this.investment, required this.onTap});

  final Investment investment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final details = [
      if (investment.cropName != null) investment.cropName!,
      if (investment.date != null) formatDate(investment.date!),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(investment.description,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.primaryText)),
                  const SizedBox(height: 4),
                  Text(details.join(' · '),
                      style:
                          TextStyle(fontSize: 13, color: colors.secondaryText)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatMoney(investment.amount),
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.primaryText)),
                  const SizedBox(height: 4),
                  PaymentLabel(investment: investment),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
