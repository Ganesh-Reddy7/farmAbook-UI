import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/screens/tractor_schedule_home.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/NegativeBarChart.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:farmabook/widgets/sectionTitle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TractorSummaryScreen extends ConsumerStatefulWidget {
  const TractorSummaryScreen({super.key});

  @override
  ConsumerState<TractorSummaryScreen> createState() =>
      _TractorSummaryScreenState();
}

class _TractorSummaryScreenState extends ConsumerState<TractorSummaryScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: appColorsOf(context).card,
      body: TractorRefresh(
        waitFor: [tractorYearlySummaryProvider.future],
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            TractorAsync(
              value: ref.watch(tractorYearlySummaryProvider),
              builder: _charts,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tractorJobs',
        tooltip: context.texts.tractorJobs,
        backgroundColor: Colors.green,
        child: const Icon(Icons.schedule_outlined, color: Colors.white),
        onPressed: () => Navigator.of(context)
            .push(SlideFromRightRoute(page: const TractorDashboard())),
      ),
    );
  }

  Widget _charts(List<JsonRow> rows) {
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final chartBg = appColorsOf(context).card;
    final years = [for (final r in rows) shortYearLabel(r['year'])];
    List<double> values(String key) => [for (final r in rows) r[key] as double];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(title: context.texts.yearlySummary, isDark: isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: isDark,
        chartBg: chartBg,
        labels: years,
        values: values('totalReturns'),
        values2: values('totalExpenses'),
        legend1: context.texts.totalReturns,
        legend2: context.texts.totalExpenses,
        barColor: Colors.green,
        barColor2: Colors.blue,
        barWidth: 16,
      ),
      const SizedBox(height: 12),
      SectionTitle(title: context.texts.areaVsFuel, isDark: isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: isDark,
        chartBg: chartBg,
        labels: years,
        values: values('acresWorked'),
        values2: values('fuelLitres'),
        legend1: context.texts.area,
        legend2: context.texts.fuel,
        barColor: Colors.brown,
        barColor2: Colors.orangeAccent,
        barWidth: 16,
      ),
      const SizedBox(height: 12),
      SectionTitle(title: context.texts.yearlyProfit, isDark: isDark),
      const SizedBox(height: 12),
      SingleMetricChart(
        height: 300,
        years: years,
        values: values('totalProfit'),
        isDark: isDark,
      ),
    ]);
  }
}
