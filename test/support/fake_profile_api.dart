import 'dart:convert';

import 'package:farmabook/core/utils/financial_year.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the endpoints behind the profile screens.
class FakeProfileApi {
  final requests = <http.Request>[];
  String password = 'old-password';
  String? photo;
  bool closed = false;

  /// While set, every call fails with this message.
  String? failure;

  final account = <String, dynamic>{
    'username': 'Ramesh Kumar',
    'phone': '9000000000',
    'email': 'ramesh@example.com',
    'isEmailVerified': true,
  };

  final farmer = <String, dynamic>{
    'dateOfBirth': '1985-03-12',
    'gender': 'MALE',
    'maskedAadhaar': 'XXXX XXXX 1234',
    'farmSizeAcres': 5.25,
    'pincode': null,
    'villageName': 'Kothur',
    'subDistrictName': 'Shadnagar',
    'districtName': 'Rangareddy',
    'stateName': 'Telangana',
    'profileSetupPercentage': 91,
  };

  final jobs = <Map<String, dynamic>>[];

  final loans = <Map<String, dynamic>>[
    _loan(1, true, 50000, 2500),
    _loan(2, false, 20000, 1000),
    {..._loan(3, true, 99999, 0), 'isClosed': true},
  ];

  static Map<String, dynamic> _loan(
          int id, bool given, double principal, double interest) =>
      {
        'id': id,
        'source': 'Loan $id',
        'isGiven': given,
        'isClosed': false,
        'principal': principal,
        'remainingPrincipal': principal,
        'currentInterest': interest,
      };

  static void signIn({
    List<String> roles = const ['FARMER'],
    Map<String, Object> settings = const {},
  }) {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user_data': jsonEncode({
        'id': 'uuid',
        'username': 'Ramesh Kumar',
        'phone': '9000000000',
        'email': 'ramesh@example.com',
        'roles': roles,
        if (roles.contains('FARMER')) 'legacyFarmerId': 42,
      }),
      ...settings,
    });
  }

  Iterable<http.Request> sent(String method) =>
      requests.where((r) => r.method == method);

  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(_reply));

  Future<http.Response> _reply(http.Request request) async {
    requests.add(request);
    http.Response json(Object? body, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    http.Response ok(Object? response) =>
        json({'result': true, 'message': 'ok', 'response': response});
    http.Response refuse(int status, String message) =>
        json({'result': false, 'message': message}, status);

    if (failure != null) return refuse(400, failure!);
    final query = request.url.queryParameters;
    final body = request.body.isEmpty ? null : jsonDecode(request.body);
    final current = financialYearOf(DateTime.now());
    switch (request.url.path.replaceFirst('/api', '')) {
      case '/users/me':
        account.addAll(Map<String, dynamic>.from(body));
        return ok(account);
      case '/users/me/password':
        if (body['currentPassword'] != password) {
          return refuse(401, 'INVALID_CREDENTIALS');
        }
        password = body['newPassword'];
        return ok(null);
      case '/users/me/photo':
        if (request.method == 'PUT') photo = body['image'];
        if (request.method == 'DELETE') photo = null;
        return ok(photo == null ? null : {'image': photo});
      case '/users/me/close':
        if (body['password'] != password) {
          return refuse(401, 'INVALID_CREDENTIALS');
        }
        closed = true;
        return ok(null);
      case '/tractor/schedule/farmer/42':
        return ok(jobs);
      case '/farmers/me':
        if (request.method == 'PATCH') {
          farmer.addAll(Map<String, dynamic>.from(body));
          if (farmer['pincode'] != null) farmer['profileSetupPercentage'] = 100;
        }
        return ok(farmer);
      case '/cultivation-reports/overview':
        return ok([
          for (var y = int.parse(query['startYear']!);
              y <= int.parse(query['endYear']!);
              y++)
            {
              'year': y,
              'totalInvestment': y == current ? 80000 : 40000,
              'totalRemaining': 0,
              'totalReturns': y == current ? 200000 : 30000,
              'profitOrLoss': y == current ? 120000 : -10000,
              'profitPercentage': 0,
            },
        ]);
      case '/cultivation-reports/crops':
        return ok({
          'topCrops': [_crop('Cotton', 90000), _crop('Maize', 30000)],
          'lowCrops': [_crop('Chilli', -5000), _crop('Maize', 30000)],
        });
      case '/tractor/yearly-stats':
        return json({
          'yearlyData': [
            {
              'year': int.parse(query['endYear']!),
              'totalExpenses': int.parse(query['endYear']!) == current ? 18000 : 25000,
              'totalReturns': int.parse(query['endYear']!) == current ? 36000 : 5000,
              'fuelLitres': 40,
              'acresWorked': 12,
            },
          ],
        });
      case '/loans/farmer/42':
        return json(loans);
      case '/parcels/getParcels':
        return ok([
          {'parcelId': 'a', 'villageName': 'Kothur', 'areaInAcres': 3.05},
          {'parcelId': 'b', 'villageName': 'Kothur', 'areaInAcres': 2.2},
        ]);
    }
    return refuse(404, 'Unknown path ${request.url.path}');
  }

  static Map<String, dynamic> _crop(String name, num profit) => {
        'cropId': name,
        'cropName': name,
        'totalInvestment': 1000,
        'totalReturns': 1000 + profit,
        'totalProduction': 10,
        'profit': profit,
      };
}
