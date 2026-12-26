import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the market endpoints with answers recorded from the real
/// backend, see test/fixtures/market.
class FakeMarketApi {
  final requests = <http.Request>[];

  /// Changes the answers: path after /market/ to the name of a fixture, or to
  /// the value itself.
  final answers = <String, Object?>{
    'summary': 'summary',
    'profile': 'profile',
    'availability': 'availability',
    'listings': 'listings',
    'listings/mine': 'listings_mine',
    'price-suggestion': 'price',
    'orders/quote': 'quote',
    'notifications': 'notices',
    'offers': 'offers_selling',
    'samples': 'samples_selling',
    'orders': 'orders_selling',
    'admin/overview': 'admin_overview',
    'admin/verifications': 'admin_verifications',
    'admin/payments': 'admin_payments',
    'admin/payouts': 'admin_payouts',
    'admin/disputes': 'admin_disputes',
    'admin/inspections': 'admin_inspections',
    'admin/inspections/done': 'admin_inspections_done',
  };

  /// "POST path" to the message the backend refuses it with.
  final refused = <String, String>{};

  static dynamic fixture(String name) => jsonDecode(
      File('test/fixtures/market/$name.json').readAsStringSync())['response'];

  static void signIn({List<String> roles = const ['FARMER']}) {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({
      'auth_token': 'abc',
      'token_expiry': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user_data': jsonEncode({
        'id': 'uuid', 'username': 'Ramesh Kumar', 'phone': '9', 'roles': roles, //
      }),
    });
  }

  /// Requests that change something, as "POST path".
  List<String> get changes => [
        for (final r in requests)
          if (r.method != 'GET') '${r.method} ${_path(r)}'
      ];

  Map<String, dynamic> bodyOf(String change) => jsonDecode(requests
      .lastWhere((r) => '${r.method} ${_path(r)}' == change)
      .body) as Map<String, dynamic>;

  static String _path(http.Request r) =>
      r.url.path.replaceFirst('/api/', '').replaceFirst('market/', '');

  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(_reply));

  Future<http.Response> _reply(http.Request request) async {
    requests.add(request);
    final path = _path(request);
    final refusal = refused['${request.method} $path'];
    if (refusal != null) {
      return _json({'result': false, 'message': refusal}, status: 409);
    }
    if (path.startsWith('locations/')) {
      return _json({
        'result': true,
        'response': [
          {'id': 'place-1', 'nameEn': 'Telangana'}
        ]
      });
    }
    Object? answer = answers[path];
    if (answer is String) answer = fixture(answer);
    if (request.method == 'GET' && !answers.containsKey(path)) {
      if (path.startsWith('files/')) {
        answer = fixture('file');
      } else {
        return _json({'result': false, 'message': 'No answer for $path'},
            status: 404);
      }
    }
    return _json({'result': true, 'message': '', 'response': answer});
  }

  http.Response _json(Object body, {int status = 200}) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);
}
