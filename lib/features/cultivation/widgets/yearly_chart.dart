import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profit_report.dart';
import '../providers/report_providers.dart';

/// Investments, returns or both for the last five years. Extra information, so
/// it is left out until loaded and when there is nothing to show.
class YearlyChart extends ConsumerWidget {
  const YearlyChart({
    super.key,
    this.showInvestment = true,
    this.showReturns = true,
  });

  final bool showInvestment;
  final bool showReturns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(yearReportsProvider).valueOrNull;
    if (reports == null) return const SizedBox.shrink();

    final current = financialYearOf(DateTime.now());
    final years = [
      for (var year = current - 4; year <= current; year++)
        if (reports[year] != null) reports[year]!,
    ];
    double investment(YearReport report) => report.investment;
    double returns(YearReport report) => report.returns;
    final series = [
      if (showInvestment) (context.texts.investment, Colors.orange, investment),
      if (showReturns) (context.texts.returns, Colors.green, returns),
    ];
    if (years.every((year) => series.every((s) => s.$3(year) == 0))) {
      return const SizedBox.shrink();
    }
    final (label1, color1, value1) = series.first;
    final second = series.length > 1 ? series[1] : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CommonBarChart(
        isDark: Theme.of(context).brightness != Brightness.dark,
        chartBg: appColorsOf(context).card,
        labels: [for (final year in years) financialYearLabel(year.year)],
        values: [for (final year in years) value1(year)],
        values2:
            second == null ? null : [for (final year in years) second.$3(year)],
        legend1: label1,
        legend2: second?.$1,
        barColor: color1,
        barColor2: second?.$2 ?? Colors.green,
        barWidth: second == null ? 18 : 12,
        height: 220,
      ),
    );
  }
}
