import 'dart:convert';
import 'dart:typed_data';

import 'package:farmabook/core/notifications/reminder_service.dart';
import 'package:farmabook/core/security/device_auth.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/features/profile/data/statement_pdf.dart';
import 'package:farmabook/features/profile/screens/help_screen.dart';
import 'package:farmabook/features/profile/widgets/photo_editor.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_profile_api.dart';

class _FakeAuth implements DeviceAuth {
  DeviceAuthResult answer = DeviceAuthResult.confirmed;
  int asked = 0;

  @override
  Future<DeviceAuthResult> ask(String reason) async {
    asked++;
    return answer;
  }
}

class _FakeReminders implements ReminderService {
  bool allowed = true;
  List<Reminder>? current;

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async =>
      current = reminders;
}

/// A picture of one pixel.
final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlE'
    'QVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

void main() {
  late FakeProfileApi api;
  late _FakeAuth auth;
  late _FakeReminders reminders;
  late List<(Uint8List, String)> shared;

  setUp(() {
    FakeProfileApi.signIn();
    api = FakeProfileApi();
    auth = _FakeAuth();
    reminders = _FakeReminders();
    shared = [];
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        deviceAuthProvider.overrideWithValue(auth),
        reminderServiceProvider.overrideWithValue(reminders),
        pickPhotoProvider.overrideWithValue((_) async => _png),
        sharePdfProvider
            .overrideWithValue((pdf, name) async => shared.add((pdf, name))),
      ],
      child: const FarmAbookApp(),
    ));
    await tester.pump(const Duration(seconds: 3)); // splash screen
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await openApp(tester);
    await tap(tester, find.byTooltip('Profile'));
  }

  Finder switchOf(String title) => find.descendant(
      of: find.widgetWithText(SwitchTile, title), matching: find.byType(Switch));
  bool isOn(WidgetTester tester, String title) =>
      tester.widget<Switch>(switchOf(title)).value;

  testWidgets('the app lock covers the app until it is confirmed',
      (tester) async {
    FakeProfileApi.signIn(settings: {'app_lock': true});
    auth.answer = DeviceAuthResult.refused;
    await api.run(() async {
      await openApp(tester);
      expect(find.text('FarmAbook is locked'), findsOneWidget);
      expect(find.byTooltip('Profile'), findsNothing);
      auth.answer = DeviceAuthResult.confirmed;
      await tap(tester, find.text('Unlock'));
      expect(find.text('FarmAbook is locked'), findsNothing);
      expect(find.byTooltip('Profile'), findsOneWidget);
    });
  });

  testWidgets('a short time away does not lock, the open apps list is covered',
      (tester) async {
    FakeProfileApi.signIn(settings: {'app_lock': true});
    await api.run(() async {
      await openApp(tester);
      expect(auth.asked, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byTooltip('Profile'), findsNothing);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(auth.asked, 1);
      expect(find.byTooltip('Profile'), findsOneWidget);
    });
  });

  testWidgets('a phone without screen lock can still log out', (tester) async {
    FakeProfileApi.signIn(settings: {'app_lock': true});
    auth.answer = DeviceAuthResult.unavailable;
    await api.run(() async {
      await openApp(tester);
      expect(find.textContaining('no screen lock'), findsOneWidget);
      await tap(tester, find.text('Log out'));
      expect(find.byType(LoginScreen), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
      expect(prefs.getBool('app_lock'), isFalse);
    });
  });

  testWidgets('the lock is only turned on and off after confirming',
      (tester) async {
    await api.run(() async {
      await openProfile(tester);
      auth.answer = DeviceAuthResult.unavailable;
      await tap(tester, switchOf('App lock'));
      expect(isOn(tester, 'App lock'), isFalse);
      expect(find.text('Set up a screen lock on your phone first'),
          findsOneWidget);
      auth.answer = DeviceAuthResult.confirmed;
      await tap(tester, switchOf('App lock'));
      expect(isOn(tester, 'App lock'), isTrue);
      auth.answer = DeviceAuthResult.refused;
      await tap(tester, switchOf('App lock'));
      expect(isOn(tester, 'App lock'), isTrue);
    });
  });

  testWidgets('reminders need permission and follow the switches',
      (tester) async {
    final soon = DateTime.now().add(const Duration(days: 30));
    api.loans.first['nextMaturityDate'] = soon.toIso8601String();
    api.jobs.add({
      'id': 1,
      'jobType': 'Seeding',
      'clientDisplayName': 'Mahesh',
      'status': 'PENDING',
      'scheduleDateTime': soon.toIso8601String(),
    });
    await api.run(() async {
      await openProfile(tester);
      reminders.allowed = false;
      await tap(tester, switchOf('Loans'));
      expect(isOn(tester, 'Loans'), isFalse);
      expect(reminders.current, isNull);

      reminders.allowed = true;
      await tap(tester, switchOf('Loans'));
      expect(reminders.current, hasLength(2));
      await tap(tester, switchOf('Tractor jobs'));
      expect(reminders.current, hasLength(3));
      await tap(tester, switchOf('Loans'));
      expect(reminders.current!.single.title, 'Tractor job in an hour');
      await tap(tester, switchOf('Tractor jobs'));
      expect(reminders.current, isEmpty);
    });
  });

  testWidgets('a photo is saved, shown in the header and removed',
      (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Personal details'));
      bool shows() => tester
          .widgetList<CircleAvatar>(find.byType(CircleAvatar))
          .every((avatar) => avatar.foregroundImage != null);
      expect(shows(), isFalse);
      await tap(tester, find.text('Change photo'));
      expect(find.text('Remove photo'), findsNothing);
      await tap(tester, find.text('Choose from gallery'));
      expect(base64Decode(api.photo!), _png);
      expect(shows(), isTrue);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.byType(BackButton));
      expect(shows(), isTrue); // main header

      await tap(tester, find.byTooltip('Profile'));
      await tap(tester, find.text('Personal details'));
      await tap(tester, find.text('Change photo'));
      await tap(tester, find.text('Remove photo'));
      expect(api.photo, isNull);
      expect(shows(), isFalse);
    });
  });

  testWidgets('closing the account needs the password and a second yes',
      (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Close account'));
      final button = find.widgetWithText(OutlinedButton, 'Close account');
      await tap(tester, button);
      expect(find.text('Enter your password to confirm'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'wrong');
      await tap(tester, button);
      await tap(tester, find.text('Close account').last);
      expect(find.text('That is not your current password'), findsOneWidget);
      expect(api.closed, isFalse);

      await tester.enterText(find.byType(TextFormField), 'old-password');
      await tap(tester, button);
      await tap(tester, find.text('Cancel'));
      expect(api.closed, isFalse);
      await tap(tester, button);
      await tap(tester, find.text('Close account').last);
      expect(api.closed, isTrue);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  testWidgets('the report is shared as a PDF', (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Reports'));
      await tap(tester, find.text('Share statement'));
      // Making a picture needs real time
      await tester.runAsync(() async {
        await tester.tap(find.text('Share as PDF'));
        for (var i = 0; i < 100 && shared.isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      final (pdf, name) = shared.single;
      expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
      expect(name, matches(r'^FarmAbook \d{4}-\d{2}\.pdf$'));
    });
  });

  testWidgets('contact rows are hidden until there is a contact',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HelpScreen()));
    expect(find.text('Contact us'), findsNothing);
    await tester.pumpWidget(
        const MaterialApp(home: HelpScreen(phone: '9000000000')));
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
  });
}
