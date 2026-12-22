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

  /// Paths that currently fail, with the status and message to reply with.
  final failures = <String, (int, String)>{};

  static void signIn() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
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
      if (parts[3] == 'range') {
        return _ok([
          for (var year = int.parse(query['startYear']!);
              year <= int.parse(query['endYear']!);
              year++)
            {
              'year': year,
              'totalAmount': _inYear(year)
                  .fold<num>(0, (sum, i) => sum + i['amount'])
                  .toDouble(),
            },
        ]);
      }
      return _ok(_inYear(int.parse(parts[3])).toList());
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

  Iterable<Map<String, dynamic>> _inYear(int year) => investments.where((i) =>
      i['date'].compareTo('$year-04-01') >= 0 &&
      i['date'].compareTo('${year + 1}-03-31') <= 0);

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
          {'id': 'crop-Rice', 'cropName': 'Rice'},
          {'id': 'crop-Maize', 'cropName': 'Maize'},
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
