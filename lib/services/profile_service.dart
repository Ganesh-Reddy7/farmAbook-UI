import 'dart:convert';
import 'dart:developer';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';

/// NOTE: the endpoint path below is a placeholder — adjust to match
/// your actual profile-completion API.
class ProfileService {
  final String? baseUrl = dotenv.env['API_BASE_URL'];

  Future<Map<String, String>> _headers() async {
    final token = await SessionManager.getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Future<bool> submitFarmerProfile({
    required String name,
    required String dateOfBirth, // yyyy-MM-dd
    required String gender,
    required String aadhaarNumber,
    required double farmSizeInAcres,
    required String pincode,
    required String villageId,
  }) async {
    final url = Uri.parse("$baseUrl/farmers/updatePersonalDetails");

    try {
      final response = await http.patch(
        url,
        headers: await _headers(),
        body: jsonEncode({
          "name": name,
          "dateOfBirth": dateOfBirth,
          appTexts.missingGender: gender,
          "aadhaarNumber": aadhaarNumber,
          "farmSizeInAcres": farmSizeInAcres,
          appTexts.missingPincode: pincode,
          "villageId": villageId,
        }),
      );

      log("Farmer profile submit :: ${response.statusCode} :: ${response.body}");

      final body = jsonDecode(response.body);
      final result = body["result"] ?? false;
      final String? message = body["message"];

      if (!result) {
        throw ApiException(message ?? appTexts.errorSaveDetails);
      }
      return true;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(appTexts.errorNoConnection);
    }
  }
}