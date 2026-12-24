import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:farmabook/widgets/NegativeBarChart.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:farmabook/widgets/sectionTitle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This year's charts by month, for one tractor or, with null, for all.
class MonthlyTractorCharts extends ConsumerWidget {
  const MonthlyTractorCharts({super.key, this.tractorId});

  final int? tractorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness != Brightness.dark;
    final chartBg = appColorsOf(context).card;
    return TractorAsync(
      value: ref.watch(tractorMonthlyStatsProvider(tractorId)),
      builder: (rows) {
        final months = [for (final r in rows) r['month'] as String];
        List<double> values(String key) =>
            [for (final r in rows) r[key] as double];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionTitle(
              title: 'Monthly Returns and Expenses (₹)', isDark: isDark),
          const SizedBox(height: 16),
          CommonBarChart(
            isDark: isDark,
            chartBg: chartBg,
            labels: months,
            values: values('returnsAmount'),
            values2: values('expenseAmount'),
            legend1: 'Returns',
            legend2: 'Expenses',
            barColor: Colors.green,
            barColor2: Colors.blue,
            barWidth: 8,
          ),
          const SizedBox(height: 16),
          SectionTitle(title: 'Monthly Fuel and Acres', isDark: isDark),
          const SizedBox(height: 16),
          CommonBarChart(
            isDark: isDark,
            chartBg: chartBg,
            labels: months,
            values: values('fuelLitres'),
            values2: values('acresWorked'),
            legend1: 'Fuel',
            legend2: 'Acres Worked',
            barColor: Colors.limeAccent,
            barColor2: Colors.brown,
            barWidth: 8,
          ),
          const SizedBox(height: 16),
          SectionTitle(title: 'Monthly Profit (₹)', isDark: isDark),
          const SizedBox(height: 16),
          SingleMetricChart(
            height: 300,
            years: months,
            values: values('totalProfit'),
            isDark: isDark,
          ),
        ]);
      },
    );
  }
}
