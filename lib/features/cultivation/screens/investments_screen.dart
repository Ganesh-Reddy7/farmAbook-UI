import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/investment.dart';
import '../providers/investment_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/crop_shares.dart';
import '../widgets/money_figures.dart';
import '../widgets/year_button.dart';
import '../widgets/yearly_chart.dart';
import 'add_investment_screen.dart';
import 'investment_detail_screen.dart';

/// The Investments tab: what was spent in one year, and what is still unpaid.
class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen>
    with AutomaticKeepAliveClientMixin {
  int _year = financialYearOf(DateTime.now());

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    refreshMoney(ref);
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
    showMessage(context, 'Investment saved');
  }

  void _open(Investment investment) => Navigator.of(context).push(
      SlideFromRightRoute(page: InvestmentDetailScreen(investment: investment)));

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
            const YearlyChart(showReturns: false),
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
    final total = investments.fold<double>(0, (sum, i) => sum + i.amount);
    final unpaid = investments.fold<double>(0, (sum, i) => sum + i.unpaid);
    return [
      MoneyFigures(figures: [
        ('Total', formatMoney(total), Colors.orange),
        ('Paid', formatMoney(total - unpaid), Colors.green),
        ('Unpaid', formatMoney(unpaid), Colors.redAccent),
      ]),
      CropShares(
        title: 'Spending by crop',
        color: Colors.orange,
        amounts: [for (final i in investments) (i.cropName, i.amount)],
      ),
      for (final investment in newestFirst)
        _InvestmentCard(
          investment: investment,
          onTap: () => _open(investment),
        ),
    ];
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatMoney(investment.amount),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.primaryText)),
                  const SizedBox(height: 4),
                  PaymentLabel(
                      investment: investment, textAlign: TextAlign.end),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
