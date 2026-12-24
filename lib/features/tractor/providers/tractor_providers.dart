import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/features/tractor/data/tractor_repository.dart';
import 'package:farmabook/features/tractor/data/tractor_service.dart';
import 'package:farmabook/features/tractor/models/expense.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/models/tractor_yearly_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef JsonRow = Map<String, dynamic>;

final tractorRepositoryProvider = Provider((ref) => TractorRepository());
final tractorServiceProvider = Provider((ref) => TractorService());

/// Every provider below watches this, so raising it reloads them all.
final _changesProvider = StateProvider((ref) => 0);

/// Call after adding or changing anything on the Tractor tab.
void refreshTractor(WidgetRef ref) =>
    ref.read(_changesProvider.notifier).state++;

TractorService _service(Ref ref) {
  ref.watch(_changesProvider);
  return ref.watch(tractorServiceProvider);
}

/// The charts show this many years, ending with the current one.
const _chartYears = 6;

int get _thisYear => financialYearOf(DateTime.now());

/// Totals of one financial year for the cards above the tabs.
final tractorStatsProvider =
    FutureProvider.autoDispose.family<TractorYearlyStats, int>((ref, year) {
  ref.watch(_changesProvider);
  return ref.watch(tractorRepositoryProvider).fetchYearlyStats(year: year);
});

final tractorYearlySummaryProvider = FutureProvider.autoDispose<List<JsonRow>>(
    (ref) => _service(ref).getYearlySummary(
        startYear: _thisYear - _chartYears + 1, endYear: _thisYear));

/// This year by month, for one tractor or, with null, for all of them.
final tractorMonthlyStatsProvider =
    FutureProvider.autoDispose.family<List<JsonRow>, int?>((ref, tractorId) =>
        _service(ref)
            .getMonthlyTractorStats(year: _thisYear, tractorId: tractorId));

final tractorListProvider = FutureProvider.autoDispose<List<JsonRow>>(
    (ref) => _service(ref).fetchTractors());

/// Expenses per year; the last row is the current year.
final tractorYearlyExpensesProvider = FutureProvider.autoDispose<List<JsonRow>>(
    (ref) => _service(ref).getYearlyExpenses(
        startYear: _thisYear - _chartYears + 1, endYear: _thisYear));

final tractorExpenseSummaryProvider =
    FutureProvider.autoDispose<Map<String, int>>(
        (ref) => _service(ref).getExpenseSummary());

final tractorExpensesProvider = FutureProvider.autoDispose
    .family<List<Expense>, TractorPeriod>((ref, period) => _service(ref)
        .getExpenses(
            filter: period.filter, year: period.year, month: period.month));

/// Returns per year; the last row is the current year.
final tractorYearlyReturnsProvider = FutureProvider.autoDispose<List<JsonRow>>(
    (ref) => _service(ref).getYearlyReturns(
        startYear: _thisYear - _chartYears + 1,
        endYear: _thisYear,
        isSummary: true));

final tractorReturnsProvider = FutureProvider.autoDispose
    .family<JsonRow, TractorPeriod>((ref, period) => _service(ref).getReturns(
        filter: period.filter, year: period.year, month: period.month));

final tractorClientsProvider = FutureProvider.autoDispose<List<JsonRow>>(
    (ref) => _service(ref).getClients());

final tractorClientActivitiesProvider = FutureProvider.autoDispose
    .family<JsonRow, int>((ref, id) => _service(ref).getClientActivities(id));

/// Planned, running and past jobs, earliest first.
final tractorJobsProvider = FutureProvider.autoDispose<List<TractorJob>>(
    (ref) => _service(ref).getJobs());
