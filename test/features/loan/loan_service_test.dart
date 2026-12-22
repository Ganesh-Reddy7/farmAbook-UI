import 'dart:convert';

import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/features/loan/data/interest_service.dart';
import 'package:farmabook/features/loan/data/loan_service.dart';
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

  test('payment, close and payment history use the loan endpoints', () async {
    final service = LoanService();
    await withReply(200, {'id': 7}, () async {
      expect(await service.addPayment(7, 50, DateTime(2026, 3, 4)), isTrue);
      expect(await service.closeLoan(7), isTrue);
    });
    final history = await withReply(
        200, [{'id': 1, 'amount': 50, 'loanId': 7}], () => service.getPaymentHistory(7));

    expect(requests.map((r) => '${r.method} ${r.url.path}'), [
      'POST /api/loans/payment',
      'PUT /api/loans/7/close',
      'GET /api/loans/7/raw-payments',
    ]);
    expect(jsonDecode(requests[0].body),
        {'amount': 50.0, 'paymentDate': '2026-03-04', 'id': 7});
    expect(history.single.amount, 50);
  });

  test('a failed loan call gives screens false or an empty list', () async {
    await withReply(403, {'message': 'ACCESS_DENIED'}, () async {
      expect(await LoanService().closeLoan(7), isFalse);
      expect(await LoanService().getLoansForFarmer(), isEmpty);
      expect(await LoanService().getPaymentHistory(7), isEmpty);
    });
    expect(requests, hasLength(3));
  });

  test('a failed interest call throws the server message', () async {
    await withReply(200, {'result': false, 'message': 'Bad dates'}, () async {
      await expectLater(
          InterestService().deleteHistory(3),
          throwsA(isA<ApiException>()
              .having((e) => e.message, 'message', 'Bad dates')));
    });
    expect(requests.single.url.path, '/api/interest/deleteHistory/3');
  });
}
