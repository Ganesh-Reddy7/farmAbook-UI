import 'dart:convert';

import 'package:farmabook/screens/loanManagement/services/interest_service.dart';
import 'package:farmabook/screens/tractorTrack/services/tractor_repository.dart';
import 'package:farmabook/services/TractorService/tractor_service.dart';
import 'package:farmabook/services/auth_service.dart';
import 'package:farmabook/services/loan_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _userUuid = '11111111-2222-3333-4444-555555555555';

String _fakeJwt() {
  final exp = DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000;
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o)));
  return '${part({'alg': 'none'})}.${part({'exp': exp})}.x';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({});
  });

  Future<T> withApi<T>(int? legacyFarmerId, Future<T> Function() body) =>
      http.runWithClient(() async {
        await AuthService().login('9000000000', 'test-password');
        await pumpEventQueue(); // login stores the session without awaiting it
        requests.clear();
        return body();
      }, () => MockClient((request) async {
            requests.add(request);
            final path = request.url.path;
            if (path == '/api/users/login') {
              return http.Response(jsonEncode({
                'result': true,
                'message': 'ok',
                'response': {
                  'token': _fakeJwt(),
                  'user': {
                    'id': _userUuid,
                    'username': 'Test Farmer',
                    'phone': '9000000000',
                    'legacyFarmerId': legacyFarmerId,
                  },
                  'profileStatus': [],
                },
              }), 200);
            }
            if (path.startsWith('/api/tractor')) {
              return http.Response(jsonEncode({
                'yearlyData': [{'year': 2026}],
                'monthlyData': [],
              }), 200);
            }
            if (path.startsWith('/api/loans/farmer')) return http.Response('[]', 200);
            if (path == '/api/loans') return http.Response('{}', 200);
            if (request.method == 'POST') {
              return http.Response(jsonEncode({
                'result': true,
                'response': {'type': 'SIMPLE', 'interest': 1.5, 'totalAmount': 2.5},
              }), 200);
            }
            return http.Response(jsonEncode({'result': true, 'response': []}), 200);
          }));

  Future<bool> addLoan() => LoanService().addLentLoan(
        source: 'Test', amount: 100, interest: 2, startDate: DateTime(2026),
        maturityYears: 1, description: '', isGiven: true);

  test('loan requests use the numeric farmer id from login', () async {
    await withApi(42, () async {
      await LoanService().getLoansForFarmer();
      await LoanService().getLentLoansForFarmer(isGiven: true);
      expect(await addLoan(), isTrue);
    });
    expect(requests.map((r) => r.url.path),
        ['/api/loans/farmer/42', '/api/loans/farmer/42/type', '/api/loans']);
    expect(jsonDecode(requests.last.body)['farmerId'], 42);
  });

  test('interest requests use the numeric farmer id from login', () async {
    await withApi(42, () async {
      final s = InterestService();
      await s.calculateSimpleInterest(
          principal: 100, rate: 2, timeInMonths: 1,
          startDate: DateTime(2026), endDate: DateTime(2026, 2));
      await s.calculateCompoundInterest(
          principal: 100, rate: 2, timeInMonths: 1,
          startDate: DateTime(2026), endDate: DateTime(2026, 2),
          compoundingFrequency: 12);
      await s.getInterestHistory();
      await s.clearHistory();
    });
    expect(requests, hasLength(4));
    expect(jsonDecode(requests[0].body)['farmerId'], 42);
    expect(jsonDecode(requests[1].body)['farmerId'], 42);
    expect(requests[2].url.path, '/api/interest/histroy/42');
    expect(requests[3].url.path, '/api/interest/deleteHistory/farmer/42');
  });

  test('a user without a farmer id sends no farmer requests', () async {
    await withApi(null, () async {
      expect(await LoanService().getLoansForFarmer(), isEmpty);
      expect(await addLoan(), isFalse);
      await expectLater(InterestService().clearHistory(), throwsException);
    });
    expect(requests, isEmpty);
  });

  test('tractor requests use the numeric farmer id from login', () async {
    await withApi(42, () async {
      final s = TractorService();
      await s.getExpenseSummary();
      await s.getMonthlyTractorStats(year: 2026, tractorId: 5);
      await s.addReturn({'tractorId': 5, 'clientName': 'Walk-in'});
      await TractorRepository().fetchYearlyStats(year: 2026);
    });
    expect(requests[0].url.path, '/api/tractor-expenses/farmer/42/summary');
    expect(requests[1].url.queryParameters,
        {'farmerId': '42', 'year': '2026', 'tractorId': '5'});
    final body = jsonDecode(requests[2].body);
    expect(body['farmerId'], '42');
    expect(body['clientId'], isNull);
    expect(requests[3].url.queryParameters['farmerId'], '42');
  });
}
