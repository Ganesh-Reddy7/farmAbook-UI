import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the backend's location, parcel, crop catalog and crop cycle
/// endpoints, with the field names of the real DTOs.
class FakeFarmApi {
  final requests = <http.Request>[];
  final parcels = <Map<String, dynamic>>[];
  final cycles = <Map<String, dynamic>>[];
  final investments = <Map<String, dynamic>>[];
  final workers = <Map<String, dynamic>>[];
  final returns = <Map<String, dynamic>>[];
  final loans = <Map<String, dynamic>>[];
  final loanPayments = <Map<String, dynamic>>[];

  /// Paths that currently fail, with the status and message to reply with.
  final failures = <String, (int, String)>{};

  static void signIn() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user_data': jsonEncode({
        'id': 'uuid',
        'username': 'Ramesh Kumar',
        'phone': '9000000000',
        'legacyFarmerId': 42,
      }),
    });
  }

  void addParcel(String id, {num? acres = 3.05, String village = 'Kothur'}) =>
      parcels.add({
        'parcelId': id,
        'villageName': village,
        'districtName': 'Rangareddy',
        'surveyNumber': '12/A',
        'areaInAcres': acres,
        'ownershipType': 'OWNED',
      });

  void addCycle(String id, String parcelId, String crop, String season,
          num area, int year, {String? localName}) =>
      cycles.add({
        'cycleId': id,
        'parcelId': parcelId,
        'year': year,
        'season': season,
        'cropId': 'crop-$crop',
        'cropName': crop,
        'cropDisplayName': localName ?? crop,
        'area': area,
        'sowingDate': '2026-07-05',
        'totalInvestment': 123456.0,
        'totalReturns': 0.0,
      });

  void addInvestment(String id, String cycleId, num amount, String date,
      {String description = 'Seeds', num? unpaid}) {
    final cycle = cycles.firstWhere((c) => c['cycleId'] == cycleId);
    investments.add({
      'investmentId': id,
      'amount': amount,
      'remainingAmount': unpaid ?? amount,
      'description': description,
      'date': date,
      'cycleId': cycleId,
      'cropName': cycle['cropName'],
      'year': cycle['year'],
      'season': cycle['season'],
    });
  }

  void addWorker(String id, String investmentId, String name, num wage,
          {bool paid = false}) =>
      workers.add({
        'workerId': id,
        'investmentId': investmentId,
        'name': name,
        'role': 'Weeding',
        'wage': wage,
        'paymentDone': paid,
      });

  /// Same rule as the backend: with workers, unpaid is their unpaid wages.
  void _recalculate(Map<String, dynamic> investment, {bool paid = false}) {
    final mine = workers
        .where((w) => w['investmentId'] == investment['investmentId'])
        .toList();
    investment['remainingAmount'] = mine.isEmpty
        ? (paid ? 0 : investment['amount'])
        : mine
            .where((w) => !w['paymentDone'])
            .fold<num>(0, (sum, w) => sum + w['wage']);
  }

  http.Response _investmentReply(http.Request request, List<String> parts) {
    final query = request.url.queryParameters;
    if (parts[1] == 'workers') {
      if (parts[2] == 'investment') {
        return _ok(
            workers.where((w) => w['investmentId'] == parts[3]).toList());
      }
      final worker = workers.firstWhere((w) => w['workerId'] == parts[2]);
      worker['paymentDone'] = query['paymentDone'] == 'true';
      _recalculate(investments
          .firstWhere((i) => i['investmentId'] == worker['investmentId']));
      return _ok(worker);
    }
    if (request.method == 'POST') {
      final body = jsonDecode(request.body);
      final List added = body['workers'] ?? [];
      final amount = added.isEmpty
          ? num.parse(query['amount']!)
          : added.fold<num>(0, (sum, w) => sum + w['wage']);
      addInvestment('new', body['cycleId'], amount, body['date'],
          description: body['description'],
          unpaid: body['paid'] == true ? 0 : amount);
      return _ok(investments.last);
    }
    if (parts[2] == 'financial-year') {
      return _ok(_inYear(investments, int.parse(parts[3])).toList());
    }
    final investment =
        investments.firstWhere((i) => i['investmentId'] == parts[2]);
    if (request.method == 'DELETE') {
      investments.remove(investment);
      return _ok(null);
    }
    if (request.method == 'PATCH') {
      final paid = query['paymentDone'] == 'true';
      for (final worker in workers) {
        if (worker['investmentId'] == parts[2]) worker['paymentDone'] = paid;
      }
      _recalculate(investment, paid: paid);
    }
    return _ok(investment);
  }

  void addReturn(String id, String cycleId, num amount, String date,
      {num quantity = 0, String? description}) {
    final cycle = cycles.firstWhere((c) => c['cycleId'] == cycleId);
    returns.add({
      'returnId': id,
      'date': date,
      'amount': amount,
      'quantity': quantity,
      'description': description,
      'cycleId': cycleId,
      'cropId': cycle['cropId'],
      'cropName': cycle['cropName'],
      'year': cycle['year'],
      'season': cycle['season'],
    });
  }

  http.Response _returnReply(http.Request request, List<String> parts) {
    if (request.method == 'POST') {
      final body = jsonDecode(request.body);
      addReturn('new', body['cycleId'], body['amount'], body['date'],
          quantity: body['quantity'] ?? 0, description: body['description']);
      return _ok(returns.last);
    }
    if (request.method == 'DELETE') {
      returns.removeWhere((r) => r['returnId'] == parts[2]);
      return _ok(null);
    }
    return _ok(_inYear(returns, int.parse(parts[3])).toList());
  }

  http.Response _reportReply(http.Request request, List<String> parts) {
    final query = request.url.queryParameters;
    num sum(Iterable<Map<String, dynamic>> rows, String key) =>
        rows.fold<num>(0, (total, row) => total + row[key]);
    if (parts[2] == 'overview') {
      return _ok([
        for (var year = int.parse(query['startYear']!);
            year <= int.parse(query['endYear']!);
            year++)
          () {
            final invested = sum(_inYear(investments, year), 'amount');
            final returned = sum(_inYear(returns, year), 'amount');
            return {
              'year': year,
              'totalInvestment': invested,
              'totalRemaining':
                  sum(_inYear(investments, year), 'remainingAmount'),
              'totalReturns': returned,
              'totalProduction': sum(_inYear(returns, year), 'quantity'),
              'profitOrLoss': returned - invested,
              'profitPercentage':
                  invested == 0 ? 0 : (returned - invested) * 100 / invested,
            };
          }(),
      ]);
    }
    Iterable<Map<String, dynamic>> rows(List<Map<String, dynamic>> all) =>
        query['year'] == null ? all : _inYear(all, int.parse(query['year']!));
    final names = {
      for (final row in [...rows(investments), ...rows(returns)])
        row['cropName'],
    };
    final crops = [
      for (final name in names)
        () {
          final invested = sum(
              rows(investments).where((r) => r['cropName'] == name), 'amount');
          final mine = rows(returns).where((r) => r['cropName'] == name);
          return {
            'cropId': 'crop-$name',
            'cropName': name,
            'cropDisplayName': cycles.firstWhere(
                (c) => c['cropName'] == name)['cropDisplayName'],
            'totalInvestment': invested,
            'totalReturns': sum(mine, 'amount'),
            'totalProduction': sum(mine, 'quantity'),
            'profit': sum(mine, 'amount') - invested,
          };
        }(),
    ]..sort((a, b) => b['profit'].compareTo(a['profit']));
    return _ok({
      'topCrops': crops.take(5).toList(),
      'lowCrops': crops.reversed.take(5).toList(),
    });
  }

  /// [matures] is a date such as 2027-07-05.
  void addLoan(int id, String name, num principal,
          {required bool lent,
          num interest = 0,
          num rate = 2,
          String started = '2026-04-10',
          String? matures,
          int? years,
          bool soon = false,
          bool closed = false}) =>
      loans.add({
        'id': id,
        'farmerId': 42,
        'source': name,
        'principal': principal,
        'updatedPrincipal': principal,
        'remainingPrincipal': closed ? 0.0 : principal,
        'amountPaid': 0.0,
        'interestRate': rate,
        'startDate': started,
        'endDate': closed ? '2026-06-30' : null,
        'isClosed': closed,
        'isGiven': lent,
        'description': '',
        'currentInterest': interest,
        'maturityPeriodYears': years,
        'nextMaturityDate': matures,
        'nearMaturity': soon,
        'lastCompoundedDate': started,
        'payments': [],
      });

  http.Response _interestReply(http.Request request) =>
      _json(request.method == 'GET'
          ? [
              for (final (id, type) in ['SIMPLE', 'COMPOUND'].indexed)
                {
                  'id': id,
                  'calculationType': type,
                  'principal': 100000,
                  'rate': 2,
                  'startDate': '2025-04-01',
                  'endDate': '2026-04-01',
                  'interestAmount': 24000,
                  'totalAmount': 124000,
                  'calculationDate': '2026-04-0${id + 1}T10:00:00',
                },
            ]
          : {'interest': 24000, 'totalAmount': 124000, 'type': 'SIMPLE'});

  /// These endpoints reply without the result/message wrapper.
  http.Response _loanReply(http.Request request, List<String> parts) {
    if (request.method == 'GET') {
      return _json(parts.last == 'raw-payments'
          ? loanPayments.where((p) => '${p['loan']}' == parts[2]).toList()
          : loans);
    }
    if (request.method == 'PUT') {
      final loan = loans.firstWhere((l) => '${l['id']}' == parts[2]);
      loan.addAll({'isClosed': true, 'remainingPrincipal': 0.0});
      return _json(loan);
    }
    final body = jsonDecode(request.body);
    if (parts.last != 'payment') {
      addLoan(99, body['source'], body['principal'], lent: body['isGiven']);
      return _json(loans.last);
    }
    final loan = loans.firstWhere((l) => l['id'] == body['id']);
    final num amount = body['amount'];
    final num due = loan['currentInterest'];
    final interest = amount < due ? amount : due;
    final num left = loan['remainingPrincipal'] - (amount - interest);
    loan.addAll({
      'amountPaid': loan['amountPaid'] + amount,
      'remainingPrincipal': left < 0 ? 0 : left,
      'currentInterest': 0,
      'isClosed': left <= 0,
    });
    loanPayments.add({
      'id': loanPayments.length + 1,
      'loan': loan['id'],
      'amount': amount,
      'interestPaid': interest,
      'principalPaid': amount - interest,
      'paymentDate': body['paymentDate'],
    });
    return _json(loan);
  }

  Iterable<Map<String, dynamic>> _inYear(
          List<Map<String, dynamic>> rows, int year) =>
      rows.where((row) =>
          row['date'].compareTo('$year-04-01') >= 0 &&
          row['date'].compareTo('${year + 1}-03-31') <= 0);

  Iterable<http.Request> sent(String method) =>
      requests.where((r) => r.method == method);

  Map<String, dynamic> bodyOf(String method) =>
      jsonDecode(sent(method).single.body);

  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(_reply));

  /// Opens [screen] on a [size] display behind an "open" button.
  Future<void> open(WidgetTester tester, Widget screen,
      {Size size = const Size(400, 1600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => screen)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  http.Response _json(Object? body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);

  http.Response _ok(Object? response) =>
      _json({'result': true, 'message': 'ok', 'response': response});

  Future<http.Response> _reply(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api', '');
    final query = request.url.queryParameters;
    final failure = failures[path];
    if (failure != null) {
      return _json({'result': false, 'message': failure.$2}, failure.$1);
    }

    List<Map<String, String>> option(String id, String name,
            [String code = '1']) => [
          {'id': id, 'nameEn': name, 'code': code},
        ];
    switch (path) {
      case '/locations/states':
        return _json([
          ...option('s1', 'Telangana', '36'),
          ...option('s2', 'Punjab', '3'),
        ]);
      case '/locations/districts':
        return _json(option('d-${query['stateId']}', 'District ${query['stateId']}'));
      case '/locations/sub-districts':
        return _json(option('sd1', 'Shamshabad'));
      case '/locations/villages':
        return _json(option('v1', 'Kothur'));
      case '/cropMetaData/categories':
        return _json([{'id': 'cat1', 'name': 'Cereals'}]);
      case '/cropMetaData/crops':
        return _json([
          for (final (name, telugu) in [('Rice', 'వరి'), ('Maize', 'మొక్కజొన్న')])
            {
              'id': 'crop-$name',
              'cropName': name,
              'vernacularName': query['stateCode'] == '36' ? telugu : name,
            },
        ].where((c) => c['cropName']!
            .toLowerCase()
            .contains((query['search'] ?? '').toLowerCase())).toList());
      case '/parcels/getParcels':
        return _ok(parcels);
      case '/parcels/area-units':
        return _ok([
          'ACRE',
          'HECTARE',
          'GUNTHA',
          if (query['stateCode'] == '3') ...['KANAL', 'MARLA'],
        ]);
      case '/parcels/createParcel':
        addParcel('new');
        return _ok(parcels.last);
      case '/parcelCropCycle/farmer/crop-cycles':
        return _ok(
            cycles.where((c) => '${c['year']}' == query['year']).toList());
    }

    final parts = path.split('/');
    if (parts[1] == 'investments' || parts[1] == 'workers') {
      return _investmentReply(request, parts);
    }
    if (parts[1] == 'interest') return _interestReply(request);
    if (parts[1] == 'loans') return _loanReply(request, parts);
    if (parts[1] == 'crop-returns') return _returnReply(request, parts);
    if (parts[1] == 'cultivation-reports') return _reportReply(request, parts);
    if (request.method == 'DELETE') {
      parcels.removeWhere((p) => p['parcelId'] == parts.last);
      cycles.removeWhere((c) => c['cycleId'] == parts.last);
      return _ok(null);
    }
    if (path.startsWith('/parcelCropCycle/parcels/')) {
      final mine = cycles.where((c) => c['parcelId'] == parts[3]);
      if (path.endsWith('available-area')) {
        final total = parcels
                .firstWhere((p) => p['parcelId'] == parts[3])['areaInAcres'] ??
            0;
        final used = mine
            .where((c) =>
                '${c['year']}' == query['year'] &&
                (c['season'] == query['season'] || c['season'] == 'YEARLY'))
            .fold<num>(0, (sum, c) => sum + c['area']);
        return _ok({
          'parcelTotalArea': total,
          'alreadyAllocatedArea': used,
          'availableArea': total - used,
          'existingAllocations': [],
        });
      }
      if (request.method == 'GET') return _ok(mine.toList());
      final body = jsonDecode(request.body);
      addCycle('new', parts[3], body['cropId'].replaceFirst('crop-', ''),
          body['season'], body['area'], body['year']);
      return _ok({...cycles.last, 'areaExceedsParcelSize': false});
    }
    return _json({'message': 'Unknown path $path'}, 404);
  }
}
