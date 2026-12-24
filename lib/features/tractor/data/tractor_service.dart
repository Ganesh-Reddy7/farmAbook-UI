import 'package:farmabook/core/l10n/texts.dart';

import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/session/session_manager.dart';

import '../models/expense.dart';
import 'package:farmabook/features/tractor/models/tractor.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';

/// Every failed call throws an ApiException.
class TractorService {
  TractorService({this.api = const ApiClient()});

  final ApiClient api;

  // ---------------- TRACTORS ----------------
  Future<void> addTractor(Map<String, dynamic> tractorData) async {
    await api.post('/tractor/addTractor', body: {
      ...tractorData,
      'farmerId': await SessionManager.requireFarmerId(),
    });
  }

  /// All tractors with their totals (profit, trips, fuel etc.)
  Future<List<Map<String, dynamic>>> fetchTractors() async {
      final farmerId = await SessionManager.requireFarmerId();
      final List list =
          await api.get('/tractor/farmer/$farmerId/getTractorDetails');
      return list.map<Map<String, dynamic>>((t) {
        return {
          'tractorId': (t['tractorId'] ?? 0),
          'serialNumber': t['serialNumber'] ?? '-',
          'model': t['model'] ?? appTexts.unknownModel,
          'make': t['make'] ?? 'N/A',
          'capacityHp': (t['capacityHp'] ?? 0).toDouble(),
          'status': t['status'] ?? 'Inactive',
          'totalExpenses': (t['totalExpenses'] ?? 0).toDouble(),
          'totalReturns': (t['totalReturns'] ?? 0).toDouble(),
          'netProfit': (t['netProfit'] ?? 0).toDouble(),
          'totalAreaWorked': (t['totalAreaWorked'] ?? 0).toDouble(),
          'totalTrips': (t['totalTrips'] ?? 0),
          'totalFuelLitres': (t['totalFuelLitres'] ?? 0).toDouble(),
        };
      }).toList();
  }

  /// Active tractors only, for dropdowns
  Future<List<Tractor>> getTractorList() async {
      final farmerId = await SessionManager.requireFarmerId();
      final List data = await api.get('/tractor/farmer/$farmerId');
      return data
          .map((e) => Tractor.fromJson(e))
          .where((t) => t.status.toLowerCase() == 'active')
          .toList();
  }

  // ---------------- CLIENTS ----------------
  Future<void> addClient(Map<String, dynamic> clientData) async {
    await api.post('/tractor-clients', body: {
      'farmerId': await SessionManager.requireFarmerId(),
      'name': clientData['name'],
      'phone': clientData['phone'],
      'address': clientData['address'] ?? '',
      'notes': clientData['notes'] ?? '',
    });
  }

  Future<List<Map<String, dynamic>>> getClients() async {
      final farmerId = await SessionManager.requireFarmerId();
      final List data = await api.get('/tractor-clients/farmer/$farmerId');
      return data.map<Map<String, dynamic>>((c) {
        return {
          'id': c['id'] ?? 0,
          'name': c['name'] ?? appTexts.unknown,
          'totalAmount': (c['totalAmount'] ?? 0).toDouble(),
          'pendingAmount': (c['pendingAmount'] ?? 0).toDouble(),
          'totalAcresWorked': (c['totalAcresWorked'] ?? 0).toDouble(),
          'totalTrips': c['totalTrips'] ?? 0,
          'phone': c['phone'],
        'clientType': c['clientType'],
        };
      }).toList();
  }

  Future<Map<String, dynamic>> getClientActivities(int clientId) async =>
      await api.get('/tractor-clients/client/$clientId/activities');

  // ---------------- EXPENSES ----------------
  Future<void> addTractorExpense(Map<String, dynamic> expenseData) async {
    await api.post('/tractor-expenses', body: {
      'tractorId': expenseData['tractorId'],
      'expenseDate': expenseData['expenseDate'],
      'type': expenseData['type'],
      'litres': expenseData['litres'] ?? 0,
      'cost': expenseData['cost'],
      'notes': expenseData['notes'],
      'farmerId': await SessionManager.requireFarmerId(),
    });
  }

  Future<List<Map<String, dynamic>>> getYearlyExpenses({
    required int startYear,
    required int endYear,
  }) async {
    final data = await api.get('/tractor-expenses/expense-trend-range', query: {
      'farmerId': await SessionManager.requireFarmerId(),
      'startYear': startYear,
      'endYear': endYear,
    });
    return _rows(data, 'yearlyData')
        .map((raw) => {
              'year': int.tryParse('${raw['year']}') ?? 0,
              'totalYearExpense': _toDouble(raw['totalYearExpense']),
              'monthlyExpenses': raw['monthlyExpenses'] ?? [],
            })
        .toList();
  }

  Future<Map<String, int>> getExpenseSummary() async {
    final farmerId = await SessionManager.requireFarmerId();
    final data = await api.get('/tractor-expenses/farmer/$farmerId/summary');
    return {
      'fuelExpense': (data['fuelExpense'] ?? 0).toInt(),
      'repairExpense': (data['repairExpense'] ?? 0).toInt(),
      'otherExpense': (data['otherExpense'] ?? 0).toInt(),
      'totalExpense': (data['totalExpense'] ?? 0).toInt(),
    };
  }

  Future<List<Expense>> getExpenses({
    required String filter,
    int? year,
    int? month,
  }) async {
    final farmerId = await SessionManager.requireFarmerId();
    final List list = await api.get(
        '/tractor-expenses/farmer/year-month-wise/$farmerId',
        query: _periodQuery(filter, year, month));
    return list.map((e) => Expense.fromJson(e)).toList();
  }

  // ---------------- RETURNS (ACTIVITIES) ----------------
  Future<void> addReturn(Map<String, dynamic> returnData) async {
    await api.post('/tractor-activities/create', body: {
      'tractorId': returnData['tractorId'],
      'farmerId': await SessionManager.requireFarmerId(),
      'activityDate': returnData['activityDate'],
      'startTime': returnData['startTime'],
      'endTime': returnData['endTime'],
      'clientName': returnData['clientName'],
      'acresWorked': returnData['acresWorked'],
      'amountEarned': returnData['amountEarned'],
      'notes': returnData['notes'],
      'clientId': returnData['clientId'], // null = walk-in client, uses clientName
    });
  }

  Future<void> addClosePayment({
    required int activityId,
    required double paymentAmount,
  }) async {
    await api.post('/tractor-activities/add-payment',
        query: {'activityId': activityId, 'paymentAmount': paymentAmount});
  }

  Future<List<Map<String, dynamic>>> getYearlyReturns({
    required int startYear,
    required int endYear,
    bool? isSummary,
  }) async {
    final farmerId = await SessionManager.requireFarmerId();
    final data = await api.get('/tractor-activities/trend/range/$farmerId',
        query: {'startYear': startYear, 'endYear': endYear});
    return _rows(data, 'yearlyData').map((raw) {
      final map = <String, dynamic>{
        'year': int.tryParse('${raw['year']}') ?? 0,
        'totalYearAmount': _toDouble(raw['totalYearAmount']),
        'monthlyActivities': raw['monthlyActivities'] ?? [],
      };
      if (isSummary == true) {
        map['totalYearAmount'] = raw['totalYearAmount'] ?? 0;
        map['totalYearReceived'] = _toDouble(raw['totalYearReceived']);
        map['totalYearRemaining'] = raw['totalYearRemaining'] ?? '';
        map['totalYearAcres'] = raw['totalYearAcres'] ?? '';
      }
      return map;
    }).toList();
  }

  Future<Map<String, dynamic>> getReturns({
    required String filter,
    int? year,
    int? month,
  }) async {
    final farmerId = await SessionManager.requireFarmerId();
    return await api.get(
        '/tractor-activities/farmer/year-month-wise/$farmerId/activities',
        query: _periodQuery(filter, year, month));
  }

  // ---------------- STATS ----------------
  Future<List<Map<String, dynamic>>> getYearlySummary({
    required int startYear,
    required int endYear,
  }) async {
    final data = await api.get('/tractor/yearly-stats', query: {
      'farmerId': await SessionManager.requireFarmerId(),
      'startYear': startYear,
      'endYear': endYear,
    });
    return _rows(data, 'yearlyData')
        .map((raw) => {
              'year': int.tryParse('${raw['year']}') ?? 0,
              'totalExpenses': _toDouble(raw['totalExpenses']),
              'totalReturns': _toDouble(raw['totalReturns']),
              'acresWorked': _toDouble(raw['acresWorked']),
              'fuelLitres': _toDouble(raw['fuelLitres']),
              'totalProfit':
                  _toDouble(raw['totalReturns']) - _toDouble(raw['totalExpenses']),
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> getMonthlyTractorStats({
    required int year,
    int? tractorId,
  }) async {
    final data = await api.get('/tractor/monthly', query: {
      'farmerId': await SessionManager.requireFarmerId(),
      'year': year,
      if (tractorId != null) 'tractorId': tractorId,
    });
    return _rows(data, 'monthlyData')
        .map((raw) => {
              'month': '${raw['month']}',
              'returnsAmount': _toDouble(raw['returnsAmount']),
              'expenseAmount': _toDouble(raw['expenseAmount']),
              'acresWorked': _toDouble(raw['acresWorked']),
              'fuelLitres': _toDouble(raw['fuelLitres']),
              'totalProfit':
                  _toDouble(raw['returnsAmount']) - _toDouble(raw['expenseAmount']),
            })
        .toList();
  }

  // ---------------- JOBS (SCHEDULE) ----------------

  Future<List<TractorJob>> getJobs() async {
    final farmerId = await SessionManager.requireFarmerId();
    final List list = await api.get('/tractor/schedule/farmer/$farmerId');
    return list.map((e) => TractorJob.fromJson(e)).toList();
  }

  Future<void> addJob(Map<String, dynamic> job) async {
    await api.post('/tractor/schedule', body: {
      ...job,
      'farmerId': await SessionManager.requireFarmerId(),
    });
  }

  Future<void> setJobStatus(int jobId, JobStatus status) => api
      .patch('/tractor/schedule/$jobId/updateStatus?status=${status.code}');

  // ---------------- HELPERS ----------------
  Map<String, dynamic>? _periodQuery(String filter, int? year, int? month) =>
      switch (filter) {
        // For one month the backend expects the calendar year
        'monthly' => {
            'year': calendarYearOf(year!, month!),
            'month': month,
          },
        'yearly' => {'year': year},
        _ => null,
      };

  List<dynamic> _rows(dynamic data, String key) =>
      data[key] as List<dynamic>? ?? [];

  double _toDouble(dynamic value) => double.tryParse('$value') ?? 0.0;
}
