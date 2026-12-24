import 'dart:convert';

import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/features/auth/screens/register_screen.dart';
import 'package:farmabook/features/auth/widgets/password_strength.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> registrations;
  late bool rolesFail;
  late http.Response registerReply;

  setUp(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api');
    registrations = [];
    rolesFail = false;
    registerReply = http.Response('{"result": true, "message": "ok"}', 201);
  });

  Future<void> run(WidgetTester tester, Future<void> Function() body) {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return http.runWithClient(() async {
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginScreen())));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await body();
    }, () => MockClient((request) async {
          if (request.url.path == '/api/roles') {
            if (rolesFail) return http.Response('', 500);
            return http.Response(
                jsonEncode({
                  'result': true,
                  'message': 'Roles fetched successfully',
                  'response': [
                    {'roleUUID': 'role-1', 'roleName': 'FARMER'},
                    {'roleUUID': 'role-2', 'roleName': 'VENDOR'},
                  ],
                }),
                200);
          }
          registrations.add(request);
          return registerReply;
        }));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  Future<void> fillDetails(WidgetTester tester) async {
    await tester.enterText(field('Full name'), ' Test Farmer ');
    await tester.enterText(field('Mobile number'), '9000000000');
    await tester.enterText(field('Email'), 'farmer@example.com');
    await tap(tester, button('Continue'));
  }

  Future<void> fillPassword(WidgetTester tester, String password,
      {String? confirm}) async {
    await tester.enterText(field('Password'), password);
    await tester.enterText(field('Confirm password'), confirm ?? password);
    await tap(tester, find.byType(Checkbox));
    await tap(tester, button('Create account'));
  }

  testWidgets('an account is created and login gets the mobile number',
      (tester) async {
    await run(tester, () async {
      await fillDetails(tester);
      await fillPassword(tester, 'longer-1');
    });
    expect(jsonDecode(registrations.single.body), {
      'username': 'Test Farmer',
      'phone': '9000000000',
      'password': 'longer-1',
      'email': 'farmer@example.com',
      'roleType': 'FARMER',
    });
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.text('Account created. Enter your password to sign in.'),
        findsOneWidget);
    expect(find.text('9000000000'), findsOneWidget);
  });

  testWidgets('the role picked from the sheet is sent', (tester) async {
    await run(tester, () async {
      await tap(tester, find.text('Farmer'));
      await tap(tester, find.text('Vendor'));
      await fillDetails(tester);
      await fillPassword(tester, 'longer-1');
    });
    expect(jsonDecode(registrations.single.body)['roleType'], 'VENDOR');
  });

  testWidgets('missing details are marked before the next step',
      (tester) async {
    await run(tester, () => tap(tester, button('Continue')));
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your mobile number'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Step 1 of 2'), findsOneWidget);
  });

  testWidgets('short or different passwords are rejected', (tester) async {
    await run(tester, () async {
      await fillDetails(tester);
      await fillPassword(tester, 'short12', confirm: 'other');
    });
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(registrations, isEmpty);
  });

  testWidgets('the terms must be accepted', (tester) async {
    await run(tester, () async {
      await fillDetails(tester);
      await tester.enterText(field('Password'), 'longer-1');
      await tester.enterText(field('Confirm password'), 'longer-1');
      await tap(tester, button('Create account'));
    });
    expect(find.text('Accept the terms to continue'), findsOneWidget);
    expect(registrations, isEmpty);
  });

  testWidgets('a rejected registration shows why, and back keeps the details',
      (tester) async {
    registerReply = http.Response(
        '{"result": false, "message": "Phone number already registered"}', 409);
    await run(tester, () async {
      await fillDetails(tester);
      await fillPassword(tester, 'longer-1');
      expect(find.text('Phone number already registered'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    });
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('farmer@example.com'), findsOneWidget);
  });

  testWidgets('roles can be loaded again after a failure', (tester) async {
    rolesFail = true;
    await run(tester, () async {
      expect(find.text('Could not load roles'), findsOneWidget);
      await fillDetails(tester);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      rolesFail = false;
      await tap(tester, find.text('Tap to try again'));
    });
    expect(find.text('Farmer'), findsOneWidget);
  });

  test('password strength', () {
    expect(PasswordStrength.score('Ab1!'), 0);
    expect(PasswordStrength.score('aaaaaaaa'), 1);
    expect(PasswordStrength.score('Abcdefg1'), 2);
    expect(PasswordStrength.score('Abcdefg1-long'), 3);
  });
}
