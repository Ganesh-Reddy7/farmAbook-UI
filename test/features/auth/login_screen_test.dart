import 'dart:convert';

import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/screens/userProfile/complete_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late List<http.Request> logins;

  setUp(() {
    logins = [];
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> signIn(WidgetTester tester,
      {String phone = '9000000000',
      String password = 'some-password',
      int status = 200,
      Object? body,
      Size size = const Size(400, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await http.runWithClient(() async {
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginScreen())));
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Mobile number'), phone);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), password);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
    }, () => MockClient((request) async {
          if (request.url.path != '/api/users/login') {
            return http.Response('[]', 200);
          }
          logins.add(request);
          return http.Response(jsonEncode(body), status);
        }));
  }

  testWidgets('a wrong password says so', (tester) async {
    await signIn(tester,
        status: 401, body: {'result': false, 'message': 'INVALID_CREDENTIALS'});
    expect(find.text('Wrong mobile number or password'), findsOneWidget);
    expect(logins.single.headers.containsKey('Authorization'), isFalse);
    expect(await SessionManager.isLoggedIn(), isFalse);
  });

  testWidgets('a locked account says so', (tester) async {
    await signIn(tester,
        status: 429, body: {'result': false, 'message': 'ACCOUNT_LOCKED'});
    expect(find.text('Too many failed attempts. Please try again later.'),
        findsOneWidget);
  });

  testWidgets('every wrong field is marked and nothing is sent',
      (tester) async {
    await signIn(tester, phone: '12345', password: '');
    expect(find.text('Enter all 10 digits'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(logins, isEmpty);
  });

  testWidgets('a farmer without a profile goes on to complete it',
      (tester) async {
    // The test font is too wide for the profile form on a phone
    await signIn(tester, size: const Size(800, 1200), body: {
      'result': true,
      'message': 'Login successful',
      'response': {
        'token': 'test-token',
        'user': {
          'id': 'user-1',
          'username': 'Test Farmer',
          'phone': '9000000000',
          'email': 'farmer@example.com',
          'roles': ['FARMER'],
        },
        'profileStatus': [
          {'roleType': 'FARMER', 'profileComplete': false},
        ],
      },
    });
    expect(jsonDecode(logins.single.body),
        {'phone': '9000000000', 'password': 'some-password'});
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
  });

  testWidgets('forgot password does not claim that a link was sent',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginScreen())));
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Password reset is not available in the app yet.'),
        findsOneWidget);
  });
}
