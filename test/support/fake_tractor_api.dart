import 'dart:convert';

import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Json = Map<String, dynamic>;

/// Stands in for the backend's tractor endpoints. Totals follow from the
/// stored activities and expenses, so changes show up on the next call.
class FakeTractorApi {
  final requests = <http.Request>[];
  final activities = <_Json>[];
  final expenses = <_Json>[];
  final clients = <_Json>[
    {'id': 2, 'name': 'Others', 'phone': null, 'clientType': 'OTHERS'},
  ];
  final jobs = <_Json>[];
  final tractors = <_Json>[
    {
      'id': 7, 'tractorId': 7, 'serialNumber': 'TS09AB1234', //
      'model': 'Mahindra 575 DI', 'capacityHp': 45, 'status': 'Active',
    },
  ];

  /// While set, every call fails with this message.
  String? failure;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', //
    'Nov', 'Dec',
  ];

  static void signIn() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user_data': jsonEncode({
        'id': 'uuid', 'username': 'F', 'phone': '9', 'legacyFarmerId': 42}),
    });
  }

  void addActivity(int id, String client, num earned, num paid, DateTime date,
          {int? clientId, int tractorId = 7, num acres = 4.5}) =>
      activities.add({
        'id': id,
        'tractorId': tractorId,
        'clientId': clientId,
        'clientName': client,
        'amountEarned': earned,
        'amountPaid': paid,
        'activityDate': apiDate(date),
        'startTime': '09:00:00',
        'endTime': '11:30:00',
        'acresWorked': acres,
        'notes': 'Ploughing',
      });

  void addExpense(int id, String type, num cost, DateTime date,
          {num litres = 0, String? notes}) =>
      expenses.add({
        'id': id,
        'tractorId': 7,
        'farmerId': 42,
        'type': type,
        'cost': cost,
        'litres': litres,
        'notes': notes,
        'expenseDate': apiDate(date),
      });

  void addJob(int id, String type, String client, DateTime when,
          {String status = 'PENDING', int? elapsed}) =>
      jobs.add({
        'id': id,
        'jobType': type,
        'clientDisplayName': client,
        'scheduleDateTime': when.toIso8601String(),
        'status': status,
        'areaInAcres': 2,
        'expectedJobCost': 2400,
        'elapsedSeconds': elapsed,
      });

  Iterable<http.Request> sent(String method) =>
      requests.where((r) => r.method == method);

  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(_reply));

  num _sum(Iterable<_Json> rows, String key) =>
      rows.fold<num>(0, (total, row) => total + (row[key] ?? 0));

  Iterable<_Json> _in(List<_Json> rows, String key, int year, [int? month]) =>
      rows.where((r) {
        final date = DateTime.parse(r[key]);
        return financialYearOf(date) == year &&
            (month == null || date.month == month);
      });

  _Json _withStatus(_Json a) => {
        ...a,
        'paymentStatus': a['amountPaid'] == 0
            ? 'PENDING'
            : a['amountPaid'] < a['amountEarned']
                ? 'PARTIALLY_PAID'
                : 'PAID',
      };

  _Json _summary(Iterable<_Json> rows) {
    final all = rows.map(_withStatus).toList();
    final byStatus = <String, List<_Json>>{};
    for (final a in all) {
      byStatus.putIfAbsent(a['paymentStatus'], () => []).add(a);
    }
    final earned = _sum(all, 'amountEarned'), paid = _sum(all, 'amountPaid');
    return {
      'activities': all,
      'statusWise': byStatus,
      'totalAmountToBeReceived': earned,
      'totalEarned': paid,
      'totalAmountRemaining': earned - paid,
      'totalAcres': _sum(all, 'acresWorked'),
    };
  }

  Object? _answer(http.Request request, String path) {
    final query = request.url.queryParameters;
    final body = request.body.isEmpty ? null : jsonDecode(request.body);
    List<_Json> years(_Json Function(int year) row) => [
          for (var y = int.parse(query['startYear']!);
              y <= int.parse(query['endYear']!);
              y++)
            {'year': y, ...row(y)},
        ];
    List<_Json> months(_Json Function(int month) row) => [
          for (final m in [4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 2, 3])
            {'month': _months[m - 1], ...row(m)},
        ];
    Iterable<_Json> forPeriod(List<_Json> rows, String key) {
      final year = int.tryParse(query['year'] ?? '');
      final month = int.tryParse(query['month'] ?? '');
      return rows.where((r) {
        final date = DateTime.parse(r[key]);
        if (year == null) return true;
        return month == null
            ? financialYearOf(date) == year
            : date.year == year && date.month == month;
      });
    }

    if (request.method == 'POST') {
      switch (path) {
        case '/tractor-activities/add-payment':
          activities.firstWhere(
                  (a) => '${a['id']}' == query['activityId'])['amountPaid'] +=
              num.parse(query['paymentAmount']!);
        case '/tractor-activities/create':
          activities.add({...body, 'id': 99, 'tractorId': int.parse(body['tractorId']), 'amountPaid': 0});
        case '/tractor-expenses':
          expenses.add({...body, 'id': 99, 'tractorId': int.parse(body['tractorId'])});
        case '/tractor-clients':
          clients.add({...body, 'id': 99, 'clientType': 'NORMAL'});
        case '/tractor/addTractor':
          tractors.add({...body, 'id': 99, 'tractorId': 99, 'capacityHp': 45});
        case '/tractor/schedule':
          addJob(99, body['jobType'], body['clientDisplayName'] ?? 'Client',
              DateTime.parse(body['scheduleDateTime']));
      }
      return {};
    }
    if (request.method == 'PATCH') {
      final job =
          jobs.firstWhere((j) => path == '/tractor/schedule/${j['id']}/updateStatus');
      job['status'] = query['status'];
      job['elapsedSeconds'] = query['status'] == 'IN_PROGRESS' ? 0 : null;
      return job;
    }
    switch (path) {
      case '/tractor/yearly-stats':
        return {
          'yearlyData': years((y) => {
                'totalExpenses': _sum(_in(expenses, 'expenseDate', y), 'cost'),
                'totalReturns':
                    _sum(_in(activities, 'activityDate', y), 'amountEarned'),
                'fuelLitres': _sum(_in(expenses, 'expenseDate', y), 'litres'),
                'acresWorked':
                    _sum(_in(activities, 'activityDate', y), 'acresWorked'),
              }),
        };
      case '/tractor/monthly':
        final year = int.parse(query['year']!);
        Iterable<_Json> mine(List<_Json> rows) => rows.where((r) =>
            query['tractorId'] == null ||
            '${r['tractorId']}' == query['tractorId']);
        return {
          'monthlyData': months((m) {
            final work = _in(mine(activities).toList(), 'activityDate', year, m);
            final spent = _in(mine(expenses).toList(), 'expenseDate', year, m);
            return {
              'returnsAmount': _sum(work, 'amountEarned'),
              'acresWorked': _sum(work, 'acresWorked'),
              'expenseAmount': _sum(spent, 'cost'),
              'fuelLitres': _sum(spent, 'litres'),
            };
          }),
        };
      case '/tractor/farmer/42/getTractorDetails':
        return [
          for (final t in tractors)
            () {
              final work =
                  activities.where((a) => a['tractorId'] == t['tractorId']);
              final spent =
                  expenses.where((e) => e['tractorId'] == t['tractorId']);
              final earned = _sum(work, 'amountEarned');
              return {
                ...t,
                'totalReturns': earned,
                'totalExpenses': _sum(spent, 'cost'),
                'netProfit': earned - _sum(spent, 'cost'),
                'totalAreaWorked': _sum(work, 'acresWorked'),
                'totalFuelLitres': _sum(spent, 'litres'),
              };
            }(),
        ];
      case '/tractor/farmer/42':
        return tractors;
      case '/tractor/schedule/farmer/42':
        return {'result': true, 'message': 'ok', 'response': jobs};
      case '/tractor-clients/farmer/42':
        return [
          for (final c in clients)
            () {
              final work = activities.where((a) => a['clientId'] == c['id']);
              return {
                ...c,
                'pendingAmount':
                    _sum(work, 'amountEarned') - _sum(work, 'amountPaid'),
                'totalAcresWorked': _sum(work, 'acresWorked'),
              };
            }(),
        ];
      case '/tractor-expenses/farmer/42/summary':
        num of(String type) =>
            _sum(expenses.where((e) => e['type'] == type), 'cost');
        final all = _sum(expenses, 'cost');
        return {
          'fuelExpense': of('Fuel'),
          'repairExpense': of('Repair'),
          'otherExpense': all - of('Fuel') - of('Repair'),
          'totalExpense': all,
        };
      case '/tractor-expenses/expense-trend-range':
        return {
          'yearlyData': years((y) => {
                'totalYearExpense':
                    _sum(_in(expenses, 'expenseDate', y), 'cost'),
                'monthlyExpenses': months((m) => {
                      'total':
                          _sum(_in(expenses, 'expenseDate', y, m), 'cost'),
                    }),
              }),
        };
      case '/tractor-expenses/farmer/year-month-wise/42':
        return forPeriod(expenses, 'expenseDate').toList();
      case '/tractor-activities/farmer/year-month-wise/42/activities':
        return _summary(forPeriod(activities, 'activityDate'));
      case '/tractor-activities/trend/range/42':
        return {
          'yearlyData': years((y) {
            final work = _in(activities, 'activityDate', y);
            final earned = _sum(work, 'amountEarned');
            final paid = _sum(work, 'amountPaid');
            return {
              'totalYearAmount': earned,
              'totalYearReceived': paid,
              'totalYearRemaining': earned - paid,
              'totalYearAcres': _sum(work, 'acresWorked'),
              'monthlyActivities': months((m) {
                final month = _in(activities, 'activityDate', y, m);
                return {
                  'total': _sum(month, 'amountEarned'),
                  'received': _sum(month, 'amountPaid'),
                };
              }),
            };
          }),
        };
    }
    final parts = path.split('/');
    if (path.startsWith('/tractor-clients/client/')) {
      return _summary(
          activities.where((a) => '${a['clientId']}' == parts[3]));
    }
    return null;
  }

  Future<http.Response> _reply(http.Request request) async {
    requests.add(request);
    http.Response json(Object? body, int status) =>
        http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    if (failure != null) return json({'message': failure}, 400);
    final answer =
        _answer(request, request.url.path.replaceFirst('/api', ''));
    return answer == null
        ? json({'message': 'Unknown path ${request.url.path}'}, 404)
        : json(answer, 200);
  }
}
