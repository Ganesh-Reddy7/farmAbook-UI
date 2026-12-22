import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/investment.dart';

/// Investments and their workers. The backend finds the farmer from the login
/// token. Errors are thrown as ApiException.
class InvestmentService {
  InvestmentService({this.api = const ApiClient()});

  final ApiClient api;

  Future<List<Investment>> getForYear(int year) async {
    final List data = await api.get('/investments/financial-year/$year') ?? [];
    return data.map((e) => Investment.fromJson(e)).toList();
  }

  Future<List<YearlyInvestment>> getYearlyTotals(
      int startYear, int endYear) async {
    final List data = await api.get(
            '/investments/financial-year/range/summary',
            query: {'startYear': startYear, 'endYear': endYear}) ??
        [];
    return data.map((e) => YearlyInvestment.fromJson(e)).toList();
  }

  Future<Investment> getInvestment(String id) async =>
      Investment.fromJson(await api.get('/investments/$id'));

  Future<List<Worker>> getWorkers(String investmentId) async {
    final List data = await api.get('/workers/investment/$investmentId') ?? [];
    return data.map((e) => Worker.fromJson(e)).toList();
  }

  Future<void> addExpense({
    required String cycleId,
    required double amount,
    required String description,
    required DateTime date,
    required bool paid,
  }) =>
      api.post('/investments', query: {
        'amount': amount
      }, body: {
        'cycleId': cycleId,
        'description': description,
        'date': apiDate(date),
        'paid': paid,
      });

  /// The amount becomes the sum of the wages, all unpaid.
  Future<void> addWages({
    required String cycleId,
    required String description,
    required DateTime date,
    required List<NewWorker> workers,
  }) =>
      api.post('/investments/create-with-workers', body: {
        'cycleId': cycleId,
        'description': description,
        'date': apiDate(date),
        'workers': [
          for (final worker in workers)
            {'name': worker.name, 'role': worker.role, 'wage': worker.wage},
        ],
      });

  /// Also marks the investment's workers.
  Future<void> setPaid(String investmentId, bool paid) =>
      api.patch('/investments/$investmentId/payment?paymentDone=$paid');

  Future<void> setWorkerPaid(String workerId, bool paid) =>
      api.patch('/workers/$workerId/payment?paymentDone=$paid');

  Future<void> delete(String investmentId) =>
      api.delete('/investments/$investmentId');
}
