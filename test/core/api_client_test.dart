import 'dart:async';
import 'dart:convert';

import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

int _inSeconds(int seconds) =>
    DateTime.now().millisecondsSinceEpoch ~/ 1000 + seconds;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues(
        {'auth_token': 'abc', 'token_expiry': _inSeconds(3600)});
  });

  Future<T> withReply<T>(
    FutureOr<http.Response> Function() reply,
    Future<T> Function() body,
  ) =>
      http.runWithClient(
          body,
          () => MockClient((request) async {
                requests.add(request);
                return reply();
              }));

  Matcher throwsApi(String message, int? status) => throwsA(isA<ApiException>()
      .having((e) => e.message, 'message', message)
      .having((e) => e.statusCode, 'statusCode', status));

  test('sends the token, query and JSON body', () async {
    await withReply(() => http.Response('[]', 200), () async {
      await const ApiClient().get('/x', query: {'isGiven': true});
      await const ApiClient().post('/y', body: {'a': 1});
    });
    expect(requests[0].url.toString(), 'http://test/api/x?isGiven=true');
    expect(requests[0].headers['Authorization'], 'Bearer abc');
    expect(requests[0].headers['Accept-Language'], 'en');
    expect(jsonDecode(requests[1].body), {'a': 1});
  });

  test('unwraps ApiResponse, passes plain JSON through, accepts empty', () async {
    Future<dynamic> get(String body) =>
        withReply(() => http.Response.bytes(utf8.encode(body), 200),
            () => const ApiClient().get('/x'));
    expect(await get('{"result":true,"response":["రైతు"]}'), ['రైతు']);
    expect(await get('{"id":1}'), {'id': 1});
    expect(await get(''), isNull);
  });

  test('turns every failure into an ApiException', () async {
    Future<dynamic> get(FutureOr<http.Response> Function() reply) =>
        withReply(reply,
            () => const ApiClient(timeout: Duration(milliseconds: 50)).get('/x'));
    await expectLater(get(() => http.Response('{"message":"Not yours"}', 403)),
        throwsApi('Not yours', 403));
    await expectLater(get(() => http.Response('', 403)),
        throwsApi('Something went wrong (403)', 403));
    await expectLater(get(() => http.Response('{"message":"SQL detail"}', 500)),
        throwsApi('Something went wrong (500)', 500));
    await expectLater(
        get(() => http.Response('{"result":false,"message":"No"}', 200)),
        throwsApi('No', 200));
    await expectLater(get(() => http.Response('<html>', 200)),
        throwsApi('Invalid server response', 200));
    await expectLater(get(() => throw http.ClientException('down')),
        throwsApi('Unable to connect to server', null));
    await expectLater(get(() => Completer<http.Response>().future),
        throwsApi('The server took too long to respond', null));
  });

  test('an expired session sends nothing and is cleared', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc', 'token_expiry': _inSeconds(-1), 'user_data': '{}'});
    await expectLater(
        withReply(() => http.Response('[]', 200), () => const ApiClient().get('/x')),
        throwsApi('Session expired. Please login again.', 401));
    expect(requests, isEmpty);
    expect(await SessionManager.getUser(), isNull);
  });
}
