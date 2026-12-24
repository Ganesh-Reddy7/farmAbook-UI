import 'dart:convert';

import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/features/tractor/screens/tractor_screen.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_profile_api.dart';

void main() {
  late FakeProfileApi api;
  final year = financialYearOf(DateTime.now());

  setUp(() {
    FakeProfileApi.signIn();
    api = FakeProfileApi();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Starts the whole app, as `main` does.
  Future<void> openApp(WidgetTester tester,
      {Size size = const Size(400, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
      ],
      child: const FarmAbookApp(),
    ));
    await tester.pump(const Duration(seconds: 3)); // splash screen
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester,
      {Size size = const Size(400, 2400)}) async {
    await openApp(tester, size: size);
    await tap(tester, find.byTooltip('Profile'));
  }

  testWidgets('shows the user, the year and the land', (tester) async {
    await api.run(() async {
      await openProfile(tester);
      expect(find.text('ramesh@example.com'), findsOneWidget);
      expect(find.text('Profit in ${financialYearLabel(year)}'),
          findsOneWidget);
      // Crops 2,00,000 - 80,000 and tractor 36,000 - 18,000
      expect(find.text('₹1,38,000'), findsOneWidget);
      expect(find.text('₹2,36,000'), findsOneWidget);
      // Open loans with interest; the closed one is left out
      expect(find.text('₹52,500'), findsOneWidget);
      expect(find.text('₹21,000'), findsOneWidget);
      expect(find.text('2 parcels, 5.25 acres'), findsOneWidget);
      expect(find.text('Add your pincode'), findsOneWidget);
    });
  });

  testWidgets('amounts can be hidden and stay hidden', (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Hide amounts'));
      expect(find.textContaining('₹1,38,000'), findsNothing);
      expect(find.text('₹ ••••'), findsNWidgets(5));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('hide_amounts'), isTrue);
    });
  });

  testWidgets('the theme is changed in the profile only', (tester) async {
    await api.run(() async {
      await openApp(tester);
      expect(find.byTooltip('Use light theme'), findsNothing);
      await tap(tester, find.byTooltip('Profile'));
      Color background() =>
          tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!;
      final dark = background();
      await tap(tester, find.text('Light'));
      expect(background(), isNot(dark));
      expect(background().computeLuminance(), greaterThan(0.8));
      await tap(tester, find.text('Dark'));
      expect(background(), dark);
    });
  });

  testWidgets('the app opens on the chosen tab', (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Open the app on'));
      await tap(tester, find.text('Tractor'));
      await tester.pumpWidget(const SizedBox());
      await openApp(tester);
      expect(find.byType(TractorScreen), findsOneWidget);
    });
  });

  testWidgets('only changed details are sent and shown at once',
      (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Personal details'));
      expect(find.text('XXXX XXXX 1234'), findsOneWidget);
      expect(find.text('Kothur, Shadnagar, Rangareddy, Telangana'),
          findsOneWidget);
      await tap(tester, find.text('Edit'));

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(field('Pincode'), '5092');
      await tap(tester, find.text('Save'));
      expect(find.text('Must be 6 digits'), findsOneWidget);
      expect(api.sent('PATCH'), isEmpty);

      await tester.enterText(field('Pincode'), '509216');
      await tester.enterText(field('Name'), 'Ramesh K');
      await tap(tester, find.text('Save'));
      expect(api.sent('PATCH').map((r) => jsonDecode(r.body)), [
        {'username': 'Ramesh K', 'email': 'ramesh@example.com'},
        {'pincode': '509216'},
      ]);
      expect(find.text('509216'), findsOneWidget);

      await tap(tester, find.byType(BackButton));
      expect(find.text('Complete your profile'), findsNothing);
      await tap(tester, find.byType(BackButton));
      expect(find.text('Ramesh K'), findsOneWidget); // header
      // Fields that are sent at login only are kept
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('user_data')!)['legacyFarmerId'], 42);
    });
  });

  testWidgets('changing the password', (tester) async {
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Change password'));
      final button = find.widgetWithText(ElevatedButton, 'Change password');
      Future<void> fill(String current, String next, String repeat) async {
        for (final (i, text) in [current, next, repeat].indexed) {
          await tester.enterText(find.byType(TextFormField).at(i), text);
        }
        await tap(tester, button);
      }

      await fill('old-password', 'new-password', 'other');
      expect(find.text('The passwords differ'), findsOneWidget);
      expect(api.sent('POST'), isEmpty);
      await fill('wrong', 'new-password', 'new-password');
      expect(find.text('That is not your current password'), findsOneWidget);
      await fill('old-password', 'new-password', 'new-password');
      expect(api.password, 'new-password');
      expect(button, findsNothing);
    });
  });

  testWidgets('reports show the chosen year and can be copied',
      (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
      return null;
    });
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Reports'));
      expect(find.text('Total profit'), findsOneWidget);
      expect(find.text('Maize'), findsOneWidget); // not twice
      await tap(tester, find.text('Share statement'));
      await tap(tester, find.text('Copy text'));
      expect(copied, contains('statement, ${financialYearLabel(year)}'));
      expect(copied, contains('Profit: ₹1,38,000'));
      expect(copied, contains('You owe: ₹21,000'));

      await tap(tester, find.byIcon(Icons.arrow_drop_down));
      await tap(tester, find.text(financialYearLabel(year - 1)).last);
      expect(find.text('Total loss'), findsOneWidget);
      expect(find.text('₹30,000'), findsWidgets); // 10,000 + 20,000
    });
  });

  testWidgets('a failed load says so and can be retried', (tester) async {
    await api.run(() async {
      api.failure = 'Server is busy';
      await openProfile(tester);
      expect(find.text('Server is busy. Tap to try again.'), findsOneWidget);
      expect(find.text('Ramesh Kumar'), findsOneWidget);
      api.failure = null;
      await tap(tester, find.text('Server is busy. Tap to try again.'));
      expect(find.text('₹1,38,000'), findsOneWidget);
    });
  });

  testWidgets('a user who is not a farmer sees no farm sections',
      (tester) async {
    FakeProfileApi.signIn(roles: ['CUSTOMER'], settings: {});
    await api.run(() async {
      await openProfile(tester);
      expect(find.text('Reports'), findsNothing);
      expect(api.requests.where((r) => r.url.path.endsWith('/farmers/me')),
          isEmpty);
      await tap(tester, find.text('Personal details'));
      expect(find.text('Farmer details'), findsNothing);
    });
  });

  testWidgets('logging out asks first and keeps the theme', (tester) async {
    FakeProfileApi.signIn(settings: {'app_theme': 'light'});
    await api.run(() async {
      await openProfile(tester);
      await tap(tester, find.text('Log out'));
      await tap(tester, find.text('Cancel'));
      expect(find.byType(LoginScreen), findsNothing);
      await tap(tester, find.text('Log out'));
      await tap(tester, find.text('Log out').last);
      expect(find.byType(LoginScreen), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
      expect(prefs.getString('app_theme'), 'light');
    });
  });

  testWidgets('every page fits on a small phone', (tester) async {
    api.account['username'] = 'Venkata Satyanarayana Subrahmanyam';
    api.loans.first['remainingPrincipal'] = 99999999.0;
    await api.run(() async {
      await openProfile(tester, size: const Size(320, 640));
      for (final (tile, inner) in [
        ('Reports', null),
        ('Personal details', 'Edit'),
        ('Change password', null),
        ('How FarmAbook works', 'What is a tractor job?'),
        ('About', null),
      ]) {
        await tester.scrollUntilVisible(find.text(tile), 150,
            scrollable: find.byType(Scrollable).hitTestable().first);
        await tap(tester, find.text(tile));
        if (inner != null) await tap(tester, find.text(inner));
        if (inner == 'Edit') await tap(tester, find.byType(BackButton));
        await tap(tester, find.byType(BackButton));
      }
    });
    expect(tester.takeException(), isNull);
  });
}
