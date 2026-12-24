import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profit_report.dart';
import '../providers/dashboard_year_provider.dart';
import '../providers/report_providers.dart';
import '../widgets/total_cards.dart';
import '../widgets/yearly_chart.dart';

/// The Summary tab: profit or loss per year and per crop.
class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key});

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen>
    with AutomaticKeepAliveClientMixin {
  int get _year => ref.read(dashboardYearProvider);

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
    ref.watch(dashboardYearProvider);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
                    actionLabel: context.texts.tryAgain,
                    onAction: _refresh,
                  ),
                ],
                data: (reports) => [
                  _yearFigures(reports[_year], reports[_year - 1]),
                  const SizedBox(height: 8),
                  const YearlyChart(),
                  _CropProfits(year: _year),
                  const _CropProfits(year: null),
                ],
              ),
        ),
      ),
    );
  }

  Widget _yearFigures(YearReport? report, YearReport? previous) {
    if (report == null || (report.investment == 0 && report.returns == 0)) {
      return StateMessage(
        icon: Icons.insights,
        message: context.texts.nothingInYearHint(financialYearLabel(_year)),
      );
    }
    final change = report.profit - (previous?.profit ?? 0);
    final hasPrevious = previous != null &&
        (previous.investment != 0 || previous.returns != 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in [
          if (report.unpaid > 0) context.texts.stillToPay(formatMoney(report.unpaid)),
          if (hasPrevious && change != 0)
            change < 0
                ? context.texts.worseThan(formatMoney(change.abs()),
                    financialYearLabel(_year - 1))
                : context.texts.betterThan(formatMoney(change.abs()),
                    financialYearLabel(_year - 1)),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(line,
                style: TextStyle(
                    fontSize: 13, color: appColorsOf(context).secondaryText)),
          ),
      ],
    );
  }
}

/// Crops ranked by profit, for one year or for all years.
class _CropProfits extends ConsumerWidget {
  const _CropProfits({required this.year});

  final int? year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = year == null ? context.texts.allYears : financialYearLabel(year!);
    return ref.watch(cropProfitsProvider(year)).when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => TextButton(
            onPressed: () => ref.invalidate(cropProfitsProvider(year)),
            child: Text(context.texts.errorWithRetry(apiErrorText(error)),
                style: const TextStyle(color: Colors.redAccent)),
          ),
          data: (report) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (report.lowest.isEmpty)
                ..._list(context, context.texts.cropsByProfit(period), report.best)
              else ...[
                ..._list(context, context.texts.bestCrops(period), report.best),
                ..._list(context, context.texts.lowestCrops(period), report.lowest),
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
      SectionTitle(title),
      for (final crop in crops)
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(crop.cropName,
                      style:
                          TextStyle(fontSize: 15, color: colors.primaryText)),
                  Text(
                      [
                        context.texts
                            .investedAmount(formatMoney(crop.investment)),
                        context.texts.returnsAmount(formatMoney(crop.returns)),
                        if (crop.quantity > 0)
                          context.texts
                              .quantityValue(formatNumber(crop.quantity)),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: profitColor(crop.profit))),
            ),
          ]),
        ),
    ];
  }
}
