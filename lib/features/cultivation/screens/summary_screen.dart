import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profit_report.dart';
import '../providers/report_providers.dart';
import '../widgets/money_figures.dart';
import '../widgets/year_button.dart';
import '../widgets/yearly_chart.dart';

/// Green for a profit, red for a loss.
Color profitColor(double profit) =>
    profit < 0 ? Colors.redAccent : Colors.green;

/// The Summary tab: profit or loss per year and per crop.
class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen>
    with AutomaticKeepAliveClientMixin {
  int _year = financialYearOf(DateTime.now());

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    refreshMoney(ref);
    try {
      await ref.read(yearReportsProvider.future);
    } catch (_) {
      // the page shows the error
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.primaryText),
        title: Text('Summary',
            style: TextStyle(
                color: colors.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: ref.watch(yearReportsProvider).when(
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
                data: (reports) => [
                  const YearlyChart(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: YearButton(
                      year: _year,
                      onChanged: (year) => setState(() => _year = year),
                    ),
                  ),
                  ..._yearFigures(reports[_year], reports[_year - 1]),
                  _CropProfits(year: _year),
                  const _CropProfits(year: null),
                ],
              ),
        ),
      ),
    );
  }

  List<Widget> _yearFigures(YearReport? report, YearReport? previous) {
    if (report == null || (report.investment == 0 && report.returns == 0)) {
      return [
        StateMessage(
          icon: Icons.insights,
          message: 'Nothing recorded for ${financialYearLabel(_year)}. Add '
              'investments and returns to see your profit.',
        ),
      ];
    }
    final colors = appColorsOf(context);
    final change = report.profit - (previous?.profit ?? 0);
    final hasPrevious = previous != null &&
        (previous.investment != 0 || previous.returns != 0);
    return [
      MoneyFigures(figures: [
        ('Invested', formatMoney(report.investment), Colors.orange),
        ('Returns', formatMoney(report.returns), Colors.green),
        (
          report.profit < 0 ? 'Loss' : 'Profit',
          formatMoney(report.profit.abs()),
          profitColor(report.profit),
        ),
      ]),
      const SizedBox(height: 8),
      for (final line in [
        if (report.investment > 0)
          '${report.profit < 0 ? 'Loss' : 'Profit'} is '
              '${formatNumber(report.profitPercentage.abs())}% of what you '
              'invested',
        if (report.unpaid > 0) '${formatMoney(report.unpaid)} still to pay',
        if (hasPrevious && change != 0)
          '${formatMoney(change.abs())} ${change < 0 ? 'worse' : 'better'} '
              'than ${financialYearLabel(_year - 1)}',
      ])
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(line,
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        ),
    ];
  }
}

/// Crops ranked by profit, for one year or for all years.
class _CropProfits extends ConsumerWidget {
  const _CropProfits({required this.year});

  final int? year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = year == null ? 'all years' : financialYearLabel(year!);
    return ref.watch(cropProfitsProvider(year)).when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => TextButton(
            onPressed: () => ref.invalidate(cropProfitsProvider(year)),
            child: Text('${apiErrorText(error)} · Tap to retry',
                style: const TextStyle(color: Colors.redAccent)),
          ),
          data: (report) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (report.lowest.isEmpty)
                ..._list(context, 'Crops by profit, $period', report.best)
              else ...[
                ..._list(context, 'Best crops, $period', report.best),
                ..._list(context, 'Lowest crops, $period', report.lowest),
              ],
            ],
          ),
        );
  }

  List<Widget> _list(
      BuildContext context, String title, List<CropProfit> crops) {
    if (crops.isEmpty) return const [];
    final colors = appColorsOf(context);
    return [
      const SizedBox(height: 24),
      Text(title,
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.primaryText)),
      for (final crop in crops)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(crop.cropName,
                      style:
                          TextStyle(fontSize: 14, color: colors.primaryText)),
                  Text(
                      [
                        'Invested ${formatMoney(crop.investment)}',
                        'Returns ${formatMoney(crop.returns)}',
                        if (crop.quantity > 0)
                          'Quantity ${formatNumber(crop.quantity)}',
                      ].join(' · '),
                      style:
                          TextStyle(fontSize: 12, color: colors.secondaryText)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(formatMoney(crop.profit),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: profitColor(crop.profit))),
            ),
          ]),
        ),
    ];
  }
}
