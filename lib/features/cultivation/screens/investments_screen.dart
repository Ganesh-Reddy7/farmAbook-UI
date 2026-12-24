import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/money_figures.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/investment.dart';
import '../providers/dashboard_year_provider.dart';
import '../providers/investment_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/crop_shares.dart';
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
  int get _year => ref.read(dashboardYearProvider);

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
    ref.read(dashboardYearProvider.notifier).state = financialYearOf(date);
    showMessage(context, context.texts.investmentSaved);
  }

  void _open(Investment investment) => Navigator.of(context).push(
      SlideFromRightRoute(page: InvestmentDetailScreen(investment: investment)));

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ref.watch(dashboardYearProvider);
    final colors = appColorsOf(context);
    final investments = ref.watch(investmentsProvider(_year));
    return Scaffold(
      backgroundColor: colors.card,
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-investment',
        tooltip: context.texts.addInvestment,
        backgroundColor: colors.accent,
        onPressed: _add,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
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
                  actionLabel: context.texts.tryAgain,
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
          message: context.texts.nothingInYear(financialYearLabel(_year)),
          actionLabel: context.texts.addInvestment,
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
        (context.texts.total, formatMoney(total), Colors.orange),
        (context.texts.paid, formatMoney(total - unpaid), Colors.green),
        (context.texts.unpaid, formatMoney(unpaid), Colors.redAccent),
      ]),
      const YearlyChart(showReturns: false),
      CropShares(
        title: context.texts.spendingByCrop,
        color: Colors.orange,
        amounts: [for (final i in investments) (i.cropName, i.amount)],
      ),
      SectionTitle(context.texts.allInvestments),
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
    return SurfaceCard(
      onTap: onTap,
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
                  style: TextStyle(fontSize: 13, color: colors.secondaryText)),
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
              PaymentLabel(investment: investment, textAlign: TextAlign.end),
            ],
          ),
        ),
      ]),
    );
  }
}
