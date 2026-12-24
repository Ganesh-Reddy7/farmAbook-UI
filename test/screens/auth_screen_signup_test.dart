import 'dart:convert';

import 'package:farmabook/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() => dotenv.loadFromString(envString: 'API_BASE_URL=http://test/api'));

  late List<http.Request> requests;

  MockClient mockClient() => MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/roles') {
          return http.Response(
            jsonEncode({
              'result': true,
              'message': 'Roles fetched successfully',
              'statusCode': 200,
              'response': [
                {'roleUUID': 'role-1', 'roleName': 'FARMER'},
                {'roleUUID': 'role-2', 'roleName': 'WORKER'},
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'result': true, 'message': 'ok'}), 201);
      });

  Future<void> openSignupAndSubmit(WidgetTester tester, String password,
      {String? role}) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: AuthScreen(toggleTheme: () {})));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Farmer'), findsOneWidget);
    if (role != null) {
      await tester.tap(find.text('Farmer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(role));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(role), findsOneWidget);
    }

    Finder field(String hint) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == hint);
    await tester.enterText(field('9876543210'), '9000000000');
    await tester.enterText(field('e.g. Ramesh Kumar'), 'Test Farmer');
    await tester.enterText(field('e.g. ramesh@example.com'), 'farmer@example.com');
    await tester.enterText(field('Enter password').first, password);
    await tester.enterText(field('Enter password').last, password);
    await tester.tap(find.textContaining('I agree to the', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account').last);
    await tester.pumpAndSettle();
  }

  Iterable<http.Request> registerCalls() =>
      requests.where((r) => r.url.path == '/api/users/register');

  testWidgets('signup rejects a 7-character password', (tester) async {
    requests = [];
    await http.runWithClient(
        () => openSignupAndSubmit(tester, 'short12'), mockClient);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(registerCalls(), isEmpty);
  });

  testWidgets('signup sends the role loaded from the API', (tester) async {
    requests = [];
    await http.runWithClient(
        () => openSignupAndSubmit(tester, 'longer-1'), mockClient);
    expect(registerCalls(), hasLength(1));
    expect(jsonDecode(registerCalls().single.body)['roleType'], 'FARMER');
  });

  testWidgets('signup sends the role picked from the sheet', (tester) async {
    requests = [];
    await http.runWithClient(
        () => openSignupAndSubmit(tester, 'longer-1', role: 'Worker'),
        mockClient);
    expect(jsonDecode(registerCalls().single.body)['roleType'], 'WORKER');
  });
}
