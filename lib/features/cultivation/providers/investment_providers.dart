import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:farmabook/core/utils/financial_year.dart';

import '../data/investment_service.dart';
import '../models/investment.dart';
import 'crop_cycle_providers.dart';

final investmentServiceProvider = Provider((ref) => InvestmentService());

/// Investments dated in one year (April to March).
final investmentsProvider = FutureProvider.autoDispose
    .family<List<Investment>, int>(
        (ref, year) => ref.watch(investmentServiceProvider).getForYear(year));

/// Totals of the last five years.
final yearlyInvestmentsProvider =
    FutureProvider.autoDispose<List<YearlyInvestment>>((ref) {
  final year = financialYearOf(DateTime.now());
  return ref.watch(investmentServiceProvider).getYearlyTotals(year - 4, year);
});

/// Call after any change to investments or payments. Crop cycles are included
/// because they show what was invested in them.
void refreshInvestments(WidgetRef ref) {
  ref.invalidate(investmentsProvider);
  ref.invalidate(yearlyInvestmentsProvider);
  ref.invalidate(cropCyclesProvider);
}
