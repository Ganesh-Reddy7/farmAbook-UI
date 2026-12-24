import 'dart:async';
import 'dart:convert';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../session/session_manager.dart';
import 'api_exception.dart';

/// The single place that talks to the backend: base URL, auth header, timeout,
/// JSON and errors. Every failure is thrown as an [ApiException].
///
/// Successful calls return the decoded JSON. Replies in the backend's
/// `ApiResponse` wrapper (`result`, `message`, `response`) are unwrapped to
/// their `response` value; older endpoints that return plain JSON are passed on
/// unchanged.
class ApiClient {
  const ApiClient({this.timeout = const Duration(seconds: 30)});

  final Duration timeout;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) =>
      _send('GET', path, query: query, authenticated: authenticated);

  /// Pass `authenticated: false` for public endpoints such as login.
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool authenticated = true,
  }) =>
      _send('POST', path,
          query: query, body: body, authenticated: authenticated);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool authenticated = true,
  }) async {
    final token = authenticated ? await SessionManager.getToken() : null;
    if (authenticated && token == null) {
      throw ApiException(appTexts.errorSessionExpired, statusCode: 401);
    }

    var uri = Uri.parse('${dotenv.env['API_BASE_URL']}$path');
    if (query != null) {
      uri = uri.replace(
        queryParameters: query.map((key, value) => MapEntry(key, '$value')),
      );
    }

    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      // Crop names come in this language
      ..headers['Accept-Language'] = appTexts.localeName;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);

    final client = http.Client();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      return _read(response);
    } on TimeoutException {
      throw ApiException(appTexts.errorTimeout);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(appTexts.errorNoConnection);
    } finally {
      client.close();
    }
  }

  dynamic _read(http.Response response) {
    final status = response.statusCode;
    final ok = status >= 200 && status < 300;

    dynamic body;
    try {
      final text = utf8.decode(response.bodyBytes);
      body = text.isEmpty ? null : jsonDecode(text);
    } on FormatException {
      if (ok) {
        throw ApiException(appTexts.errorInvalidResponse, statusCode: status);
      }
    }

    final wrapped = body is Map && body['result'] is bool;
    if (ok && !(wrapped && body['result'] == false)) {
      return wrapped ? body['response'] : body;
    }

    // Do not show internal error details from the server
    final message = body is Map && status < 500 ? body['message'] : null;
    throw ApiException(
      message is String && message.isNotEmpty
          ? message
          : appTexts.errorStatus(status),
      statusCode: status,
    );
  }
}
