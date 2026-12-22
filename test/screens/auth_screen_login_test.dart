import 'dart:convert';

import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> signIn(WidgetTester tester, int status, String code) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Finder field(String hint) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == hint);

    await http.runWithClient(() async {
      await tester.pumpWidget(MaterialApp(home: AuthScreen(toggleTheme: () {})));
      await tester.pumpAndSettle();
      await tester.enterText(field('9876543210'), '9000000000');
      await tester.enterText(field('Enter password').first, 'wrong-password');
      await tester.tap(find.text('Sign In').last);
      await tester.pumpAndSettle();
    }, () => MockClient((request) async {
          expect(request.headers.containsKey('Authorization'), isFalse);
          return http.Response(
              jsonEncode({'result': false, 'message': code}), status);
        }));
  }

  testWidgets('a wrong password says so', (tester) async {
    await signIn(tester, 401, 'INVALID_CREDENTIALS');
    expect(find.text('Wrong mobile number or password'), findsOneWidget);
    expect(await SessionManager.isLoggedIn(), isFalse);
  });

  testWidgets('a locked account says so', (tester) async {
    await signIn(tester, 429, 'ACCOUNT_LOCKED');
    expect(find.text('Too many failed attempts. Please try again later.'),
        findsOneWidget);
  });
}
