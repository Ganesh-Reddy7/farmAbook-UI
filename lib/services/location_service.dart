import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/location_option.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';

/// NOTE: the endpoint paths and query param names below are placeholders —
/// adjust them to match your actual location API.
class LocationService {
  final String? baseUrl = dotenv.env['API_BASE_URL'];

  Future<Map<String, String>> _headers() async {
    final token = await SessionManager.getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Future<List<LocationOption>> _get(String path) async {
    final url = Uri.parse("$baseUrl$path");
    try {
      final response = await http.get(url, headers: await _headers());
      log("Location GET $path :: ${response.statusCode} :: ${response.body}");

      final body = jsonDecode(response.body);

      List<dynamic> rawList;
      if (body is List) {
        rawList = body;
      } else if (body is Map<String, dynamic>) {
        final bool result = body["result"] ?? true;
        final String message = body["message"] ?? "Unable to load options";
        if (!result) throw ApiException(message);
        final data = body["response"];
        if (data is! List) throw ApiException("Invalid server response");
        rawList = data;
      } else {
        throw ApiException("Invalid server response");
      }

      return rawList
          .map((e) => LocationOption.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Unable to connect to server");
    }
  }

  Future<List<LocationOption>> fetchStates() => _get("/locations/states");

  Future<List<LocationOption>> fetchDistricts(String stateId) =>
      _get("/locations/districts?stateId=$stateId");

  Future<List<LocationOption>> fetchSubDistricts(String districtId) =>
      _get("/locations/sub-districts?districtId=$districtId");

  Future<List<LocationOption>> fetchVillages(String subDistrictId) =>
      _get("/locations/villages?subDistrictId=$subDistrictId");
}