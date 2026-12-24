import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/auth/screens/login_screen.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_profile_api.dart';

void main() {
  tearDown(() => useLanguage(AppLanguage.english));

  Map<String, dynamic> texts(AppLanguage language) => jsonDecode(
      File('lib/l10n/app_${language.code}.arb').readAsStringSync());

  Iterable<String> names(Map<String, dynamic> file) =>
      file.keys.where((name) => !name.startsWith('@'));

  test('every text exists in every language, with the same values in it', () {
    final english = texts(AppLanguage.english);
    Set<String> values(String text) =>
        RegExp(r'\{(\w+)[,}]').allMatches(text).map((m) => m[1]!).toSet();
    for (final language in AppLanguage.values) {
      final file = texts(language);
      expect(names(file).toSet(), names(english).toSet(),
          reason: language.name);
      for (final name in names(file)) {
        expect((file[name] as String).trim(), isNotEmpty, reason: name);
        expect(values(file[name]), values(english[name]), reason: name);
      }
    }
  });

  test('starts with the first phone language the app has', () {
    expect(AppLanguage.ofPhone(const [Locale('ta'), Locale('hi', 'IN')]),
        AppLanguage.hindi);
    expect(AppLanguage.ofPhone(const [Locale('fr')]), AppLanguage.english);
  });

  test('English still works after a date was formatted', () {
    formatDate(DateTime(2026, 7, 5));
    expect(appTexts.save, 'Save');
  });

  test('errors follow the language, unknown ones stay readable', () {
    useLanguage(AppLanguage.telugu);
    expect(apiErrorText(ApiException('This email is already registered')),
        'ఈ ఇమెయిల్ ఇప్పటికే నమోదైంది');
    expect(apiErrorText(ApiException('Something rare')), 'Something rare');
    expect(formatMoney(123456), '₹1,23,456');
  });

  Future<void> open(WidgetTester tester,
      {List<Locale> phone = const [Locale('en', 'IN')]}) async {
    tester.view.physicalSize = const Size(320, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        phoneLanguagesProvider.overrideWithValue(phone),
      ],
      child: const FarmAbookApp(),
    ));
    await tester.pump(const Duration(seconds: 3)); // splash screen
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('the language can be changed before login and is remembered',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    await tap(tester, find.text('English'));
    await tap(tester, find.text('हिन्दी'));
    expect(find.text('आपका स्वागत है'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('app_language'),
        'hi');

    // Closed and opened again
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('आपका स्वागत है'), findsOneWidget);
  });

  testWidgets('a phone in Telugu starts in Telugu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, phone: const [Locale('te', 'IN')]);
    expect(find.text('స్వాగతం'), findsOneWidget);
  });

  testWidgets('the profile changes at once, down to the dates',
      (tester) async {
    FakeProfileApi.signIn();
    await FakeProfileApi().run(() async {
      await open(tester);
      await tap(tester, find.byTooltip('Profile'));
      await tap(tester, find.text('Language'));
      await tap(tester, find.text('తెలుగు'));
      expect(find.text('ప్రొఫైల్'), findsOneWidget);
      expect(find.text('Profile'), findsNothing);
      expect(find.text('2 భూములు, 5.25 ఎకరాలు'), findsOneWidget);
      await tap(tester, find.text('వ్యక్తిగత వివరాలు'));
      expect(find.text('12 మార్చి 1985'), findsOneWidget);
      expect(find.text('పురుషుడు'), findsOneWidget);
    });
  });
}
