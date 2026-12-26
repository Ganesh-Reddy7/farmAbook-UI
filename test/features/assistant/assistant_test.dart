import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:farmabook/features/assistant/models/answer.dart';
import 'package:farmabook/features/assistant/screens/assistant_screen.dart';
import 'package:farmabook/features/assistant/widgets/assistant_icon.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../support/fake_market_api.dart';

/// Answers recorded from the backend.
final Map<String, dynamic> _answers =
    jsonDecode(File('test/fixtures/assistant.json').readAsStringSync());

void main() {
  final asked = <Map<String, dynamic>>[];
  var ready = true;
  Object? reply;
  Completer<void>? wait;

  http.Response json(Object? response, {int status = 200, String message = ''}) =>
      http.Response.bytes(
          utf8.encode(jsonEncode({
            'result': status == 200, 'message': message, 'response': response, //
          })),
          status);

  Future<http.Response> answer(http.Request request) async {
    if (request.url.path.endsWith('/ai/status')) return json({'ready': ready});
    if (!request.url.path.endsWith('/ai/chat')) return json(null);
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    asked.add(body);
    await wait?.future;
    if (reply is String) return json(null, status: 409, message: '$reply');
    return json(reply ?? _answers[body['topic']]);
  }

  setUp(() {
    asked.clear();
    ready = true;
    reply = null;
    wait = null;
    FakeMarketApi.signIn();
  });

  Future<void> run(Future<void> Function() body) =>
      http.runWithClient(body, () => MockClient(answer));

  Future<void> open(WidgetTester tester, [Widget? page]) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(home: page ?? const AssistantScreen())));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.byTooltip('Send'));
  }

  testWidgets('every suggested question gets its figures', (tester) async {
    await run(() async {
      await open(tester);
      for (final (question, sentence, figure) in [
        ('How is my farm doing?', 'Your farm at a glance', '₹98,500'),
        ('What is my profit?', 'You made a profit of ₹43,500', '₹1,42,000'),
        ('Which crop is best?', 'Best crop: Rice', '-₹500'),
        ('Whom do I still have to pay?', 'You still have to pay ₹6,200', '₹3,700'),
        ('What have I sown?', 'Crops you have sown: 2', null),
        ('Compare with earlier years', 'Your last years', '-₹5,000'),
      ]) {
        final chip = find.widgetWithText(ActionChip, question);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(find.text(sentence), findsOneWidget, reason: question);
        if (figure != null) expect(find.text(figure), findsWidgets);
      }
      expect(find.textContaining('Lakshmi'), findsOneWidget);
      expect(asked.every((body) => !body.containsKey('question')), isTrue);
    });
  });

  testWidgets('loans show both directions with interest', (tester) async {
    final taken = Answer.fromJson(_answers['LOANS_TAKEN']);
    expect(taken.owedInterest, greaterThan(0));
    await run(() async {
      await open(tester);
      await tester.tap(find.widgetWithText(ActionChip, 'What do I have to repay?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('You have to repay ₹5'), findsOneWidget);
      expect(find.text('You will get back'), findsOneWidget);
      expect(find.text('Sharma'), findsOneWidget);
      expect(find.text('Suresh'), findsNothing);
    });
  });

  testWidgets('a typed question is sent and shows what was understood',
      (tester) async {
    reply = _answers['cotton'];
    await run(() async {
      await open(tester);
      await type(tester, ' How much did I spend on cotton? ');
      await tester.pumpAndSettle();
      expect(asked.single, {'question': 'How much did I spend on cotton?'});
      expect(find.text('2026-27 · Diploid Cotton'), findsOneWidget);
      expect(find.text('₹46,500'), findsWidgets);
    });
  });

  testWidgets('waits for one answer before the next question', (tester) async {
    wait = Completer();
    reply = _answers['PROFIT'];
    await run(() async {
      await open(tester);
      await type(tester, 'Profit?');
      await tester.pump();
      expect(find.text('Looking in your records…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      expect(find.textContaining('can take a minute'), findsOneWidget);
      await type(tester, 'Again?');
      await tester.pump();
      expect(asked, hasLength(1));
      wait!.complete();
      await tester.pumpAndSettle();
      expect(find.text('You made a profit of ₹43,500'), findsOneWidget);
    });
  });

  testWidgets('without the AI the suggested questions still work',
      (tester) async {
    ready = false;
    await run(() async {
      await open(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('not available right now'), findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'What is my profit?'));
      await tester.pumpAndSettle();
      expect(find.text('You made a profit of ₹43,500'), findsOneWidget);
    });
  });

  testWidgets('says why there is no answer', (tester) async {
    await run(() async {
      await open(tester);
      for (final (answer, text) in [
        ('The assistant is busy. Please try again in a moment', 'Many farmers'),
        (_answers['OTHER'], 'I can only answer about your own records'),
        ({'topic': 'PROFIT', 'year': 2026, 'missingCrop': 'Maize', 'rows': []},
            'You have no records for Maize'),
        ({'topic': 'PROFIT', 'year': 2025, 'spent': 0, 'earned': 0, 'profit': 0, 'rows': []},
            'No spending or earnings recorded'),
      ]) {
        reply = answer;
        await type(tester, 'Question');
        await tester.pumpAndSettle();
        expect(find.textContaining(text), findsOneWidget);
      }
    });
  });

  testWidgets('only farmers see the button', (tester) async {
    for (final (role, found) in [('FARMER', true), ('BUYER', false)]) {
      FakeMarketApi.signIn(roles: [role]);
      await run(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(const ProviderScope(
            child: MaterialApp(home: MainDashboardScreen())));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byTooltip('Ask Agrivo'),
            found ? findsOneWidget : findsNothing, reason: role);
        tester.takeException();
      });
    }
  });

  group('the icon', () {
    double turns(WidgetTester tester) => tester
        .widget<RotationTransition>(find.descendant(
            of: find.byType(AssistantIcon),
            matching: find.byType(RotationTransition)))
        .turns
        .value;

    testWidgets('spins when it appears and when the app is opened again',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AssistantIcon()));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(turns(tester), 0, reason: 'the leaves move first');
      await tester.pump(const Duration(milliseconds: 500));
      expect(turns(tester), inExclusiveRange(0, 2));
      await tester.pumpAndSettle();
      expect(turns(tester), 2);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(turns(tester), 0, reason: 'the leaves move first');
      await tester.pump(const Duration(milliseconds: 500));
      expect(turns(tester), inExclusiveRange(0, 2));
      await tester.pumpAndSettle();
      expect(turns(tester), 2);
    });

    testWidgets('stays still when animations are switched off',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: AssistantIcon())));
      await tester.pump(const Duration(milliseconds: 300));
      expect(turns(tester), 0);
    });
  });
}
