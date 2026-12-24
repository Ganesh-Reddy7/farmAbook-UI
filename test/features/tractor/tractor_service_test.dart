import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/features/tractor/data/tractor_service.dart';
import 'package:farmabook/features/tractor/screens/add_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user_data': jsonEncode({
        'id': 'uuid', 'username': 'F', 'phone': '9', 'legacyFarmerId': 42}),
    });
  });

  Future<T> withReply<T>(int status, Object body, Future<T> Function() run) =>
      http.runWithClient(
          run,
          () => MockClient((request) async {
                requests.add(request);
                return http.Response(jsonEncode(body), status);
              }));

  String urlOf(http.Request r) =>
      '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}';

  test('write calls use the tractor endpoints', () async {
    final s = TractorService();
    await withReply(200, {'id': 1}, () async {
      await s.addTractor({'model': 'X'});
      await s.addClient({'name': 'C', 'phone': '9'});
      await s.addTractorExpense({'tractorId': 5, 'cost': 10});
      await s.addClosePayment(activityId: 3, paymentAmount: 50);
    });
    expect(requests.map(urlOf), [
      'POST /api/tractor/addTractor',
      'POST /api/tractor-clients',
      'POST /api/tractor-expenses',
      'POST /api/tractor-activities/add-payment?activityId=3&paymentAmount=50.0',
    ]);
    for (final r in requests.take(3)) {
      expect(jsonDecode(r.body)['farmerId'], 42);
    }
  });

  test('filters become query parameters', () async {
    final s = TractorService();
    await withReply(200, [], () async {
      await s.getExpenses(filter: 'monthly', year: 2026, month: 3);
      await s.getExpenses(filter: 'yearly', year: 2026);
      await s.getExpenses(filter: 'all', year: 2026);
    });
    await withReply(200, {'activities': []},
        () => s.getReturns(filter: 'yearly', year: 2026));
    const expenses = 'GET /api/tractor-expenses/farmer/year-month-wise/42';
    expect(requests.map(urlOf), [
      // March of the year 2026-27
      '$expenses?year=2027&month=3',
      '$expenses?year=2026',
      expenses,
      'GET /api/tractor-activities/farmer/year-month-wise/42/activities?year=2026',
    ]);
  });

  test('stats are converted and profit is calculated', () async {
    final rows = await withReply(200, {
      'yearlyData': [{'year': 2026, 'totalReturns': 100, 'totalExpenses': 30.5}]
    }, () => TractorService().getYearlySummary(startYear: 2026, endYear: 2026));
    expect(rows.single['totalProfit'], 69.5);
    expect(rows.single['fuelLitres'], 0.0);
  });

  test('failures throw instead of looking like no data', () async {
    final s = TractorService();
    await withReply(403, {'message': 'ACCESS_DENIED'}, () async {
      await expectLater(s.addTractor({}), throwsA(isA<ApiException>()));
      await expectLater(s.getExpenseSummary(), throwsA(isA<ApiException>()));
      await expectLater(s.fetchTractors(), throwsA(isA<ApiException>()));
      await expectLater(s.getTractorList(), throwsA(isA<ApiException>()));
      await expectLater(s.getClients(), throwsA(isA<ApiException>()));
    });
  });

  Future<void> saveClient(WidgetTester tester, int status) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await withReply(status, {'message': 'Not allowed'}, () async {
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddClientPage())),
              child: const Text('open'),
            ),
          ),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Ramesh');
      await tester.enterText(find.byType(TextFormField).at(1), '9000000000');
      await tester.tap(find.byWidgetPredicate((w) => w is ElevatedButton));
      await tester.pumpAndSettle();
    });
    expect(requests, hasLength(1));
  }

  testWidgets('adding a client closes the page', (tester) async {
    await saveClient(tester, 200);
    expect(find.text('✅ Client added successfully!'), findsOneWidget);
    expect(find.byType(AddClientPage), findsNothing);
  });

  testWidgets('a rejected client keeps the page open with the reason',
      (tester) async {
    await saveClient(tester, 403);
    expect(find.text('Not allowed'), findsOneWidget);
    expect(find.byType(AddClientPage), findsOneWidget);
  });
}
