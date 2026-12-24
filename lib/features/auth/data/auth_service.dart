import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/session/session_manager.dart';

import 'package:farmabook/features/auth/models/role_type.dart';
import 'package:farmabook/models/user.dart';

class AuthService {
  AuthService({this.api = const ApiClient()});

  final ApiClient api;

  /// The backend sends these codes as the message of a failed login.
  static const _loginErrors = {
    'INVALID_CREDENTIALS': 'Wrong mobile number or password',
    'ACCOUNT_DISABLED': 'This account has been disabled',
    'ACCOUNT_LOCKED': 'Too many failed attempts. Please try again later.',
  };

  /// ---------------- LOGIN ----------------
  /// Never log this response: it contains the login token.
  Future<User> login(String phone, String password) async {
    final dynamic data;
    try {
      data = await api.post('/users/login',
          authenticated: false, body: {'phone': phone, 'password': password});
    } on ApiException catch (e) {
      throw ApiException(_loginErrors[e.message] ?? e.message,
          statusCode: e.statusCode);
    }
    if (data == null) throw ApiException('Invalid server response');

    final user = User.fromJson(data['user']);

    // "profileStatus" is a sibling of "user" in the response, not nested
    // inside it — attach it to the User separately.
    user.profileStatus = (data['profileStatus'] as List<dynamic>? ?? [])
        .map((e) => ProfileStatus.fromJson(e as Map<String, dynamic>))
        .toList();

    await SessionManager.saveToken(data['token']);
    await SessionManager.saveUser(user.toJson());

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
    await api.post('/users/register', authenticated: false, body: {
      'username': username,
      'phone': phone,
      'password': password,
      'email': email,
      'roleType': roleType,
    });
    return true;
  }

  /// ---------------- ROLE TYPES ----------------
  /// Fetches the list of selectable roles for registration.
  /// Public endpoint: GET /api/roles (the backend leaves out ADMIN).
  Future<List<RoleType>> fetchRoleTypes() async {
    final data = await api.get('/roles', authenticated: false);
    if (data is! List) throw ApiException('Invalid server response');
    return data
        .map((e) => RoleType.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// ---------------- GET TOKEN ----------------
  Future<String?> getToken() async => SessionManager.getToken();

  /// ---------------- LOGOUT ----------------
  Future<void> logout() async => SessionManager.clear();
}
