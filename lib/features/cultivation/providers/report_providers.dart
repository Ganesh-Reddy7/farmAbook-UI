import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/report_service.dart';
import '../models/profit_report.dart';
import 'crop_cycle_providers.dart';
import 'crop_return_providers.dart';
import 'investment_providers.dart';

final reportServiceProvider = Provider((ref) {
  ref.watch(languageProvider); // crop names
  return ReportService();
});

/// Every year the app lets the user pick, plus the one before for comparison.
/// Shared by the dashboard cards and the charts.
final yearReportsProvider =
    FutureProvider.autoDispose<Map<int, YearReport>>((ref) async {
  final current = financialYearOf(DateTime.now());
  final reports = await ref
      .watch(reportServiceProvider)
      .getOverview(current - 5, current + 1);
  return {for (final report in reports) report.year: report};
});

/// Profit per crop in one year, or in all years for null.
final cropProfitsProvider = FutureProvider.autoDispose
    .family<CropProfitReport, int?>(
        (ref, year) => ref.watch(reportServiceProvider).getCropProfits(year));

/// Call after any change to investments, payments or returns: reloads
/// everything that shows money.
void refreshMoney(WidgetRef ref) {
  ref.invalidate(investmentsProvider);
  ref.invalidate(cropReturnsProvider);
  ref.invalidate(yearReportsProvider);
  ref.invalidate(cropProfitsProvider);
  ref.invalidate(cropCyclesProvider);
}
