import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:developer';

import '../models/user.dart';
import '../models/RoleType.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';

class AuthService {
  final String? baseUrl = dotenv.env['API_BASE_URL'];

  /// ---------------- LOGIN ----------------
  Future<User> login(String phone, String password) async {
    final url = Uri.parse("$baseUrl/users/login");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"phone": phone, "password": password}),
      );

      return _handleLoginResponse(response);

    } catch (e) {
      throw ApiException("Unable to connect to server");
    }
  }

  User _handleLoginResponse(http.Response response) {
    log("Login Status: ${response.statusCode}");
    log("Login Body: ${response.body}");

    final body = jsonDecode(response.body);
    log("GKaaxx :: ${body}");
    final bool result = body["result"] ?? false;
    final String message = body["message"] ?? "Unknown error";

    if (!result) {
      throw ApiException(message);
    }

    final data = body["response"];
    if (data == null) {
      throw ApiException("Invalid server response");
    }

    final token = data["token"];
    final user = User.fromJson(data["user"]);

    // "profileStatus" is a sibling of "user" in the response, not nested
    // inside it — attach it to the User separately.
    final profileStatusRaw = data["profileStatus"] as List<dynamic>? ?? [];
    user.profileStatus = profileStatusRaw
        .map((e) => ProfileStatus.fromJson(e as Map<String, dynamic>))
        .toList();

    log("GKaaxx :: ${token} , ${user}");


    // IMPORTANT: Save token & expiry here
    SessionManager.saveToken(token);
    SessionManager.saveUser(user.toJson());

    return user;
  }

  /// ---------------- REGISTER ----------------
  Future<bool> register({
    required String username,
    required String phone,
    required String password,
    required String email,
    required String roleType,
  }) async {
    final url = Uri.parse("$baseUrl/users/register");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "phone": phone,
          "password": password,
          "email": email,
          "roleType": roleType,
        }),
      );

      return _handleRegisterResponse(response);

    } catch (e) {
      throw ApiException("Unable to connect to server");
    }
  }

  bool _handleRegisterResponse(http.Response response) {
    final body = jsonDecode(response.body);

    final result = body["result"] ?? false;
    final String? message = body["message"];

    if (!result) {
      throw ApiException(message ?? "Registration failed");
    }

    return true;
  }

  /// ---------------- ROLE TYPES ----------------
  /// Fetches the list of selectable roles for registration.
  /// Public endpoint: GET /api/roles (the backend leaves out ADMIN).
  Future<List<RoleType>> fetchRoleTypes() async {
    final url = Uri.parse("$baseUrl/roles");

    try {
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      log("RoleTypes Status: ${response.statusCode}");
      log("RoleTypes Body: ${response.body}");

      final body = jsonDecode(response.body);

      // Supports two shapes:
      // 1) { "result": true, "response": [ {roleName, roleUUID}, ... ] }
      // 2) [ {roleName, roleUUID}, ... ]  (a raw list)
      List<dynamic> rawList;
      if (body is List) {
        rawList = body;
      } else if (body is Map<String, dynamic>) {
        final bool result = body["result"] ?? true;
        final String message = body["message"] ?? "Unable to load roles";
        if (!result) {
          throw ApiException(message);
        }
        final data = body["response"];
        if (data is! List) {
          throw ApiException("Invalid server response");
        }
        rawList = data;
      } else {
        throw ApiException("Invalid server response");
      }

      return rawList
          .map((e) => RoleType.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException("Unable to connect to server");
    }
  }

  /// ---------------- GET TOKEN ----------------
  Future<String?> getToken() async => SessionManager.getToken();

  /// ---------------- LOGOUT ----------------
  Future<void> logout() async => SessionManager.clear();
}