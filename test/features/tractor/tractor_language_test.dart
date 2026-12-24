import 'dart:convert';

import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/tractor/models/tractor_labels.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_tractor_api.dart';

void main() {
  tearDown(() => useLanguage(AppLanguage.english));

  test('backend values keep their English text in English', () {
    useLanguage(AppLanguage.english);
    expect(monthLabel('APR'), 'Apr');
    expect(monthLabel('Sep'), 'Sep');
    expect(monthLabel(''), '');
    expect(paymentStatusLabel('PARTIALLY_PAID'), 'PARTIALLY PAID');
    expect(paymentStatusLabel('SOMETHING_NEW'), 'SOMETHING NEW');
    expect(expenseTypeLabel('Tyres'), 'Tyres');
    expect(clientLabel('Others'), 'Others');
  });

  test('chart months are short in every language', () async {
    await initializeDateFormatting();
    useLanguage(AppLanguage.telugu);
    expect(monthLabel('APR'), 'ఏ');
    useLanguage(AppLanguage.hindi);
    expect(monthLabel('Apr'), 'अ');
  });

  for (final (language, tabs, others, fuel, repair, paid) in [
    (AppLanguage.telugu, ['సారాంశం', 'ఖర్చులు', 'రాబడి', 'ట్రాక్టర్'], 'ఇతరులు',
        'డీజిల్', 'రిపేర్', 'చెల్లించారు'),
    (AppLanguage.hindi, ['सारांश', 'खर्चे', 'आमदनी', 'ट्रैक्टर'], 'अन्य लोग',
        'डीज़ल', 'मरम्मत', 'चुकाया'),
  ]) {
    testWidgets('the Tractor tab is shown in ${language.name}',
        (tester) async {
      tester.view.physicalSize = const Size(320, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FakeTractorApi.signIn();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', language.code);
      final today = DateTime.now();
      final api = FakeTractorApi()
        ..addActivity(1, 'Ramesh', 5000, 5000, today)
        ..addActivity(2, 'Others', 3000, 0, today)
        ..addExpense(1, 'Repair', 500, today);

      Future<void> tap(Finder finder) async {
        // Scrolling to something already visible would also move the tab view
        if (finder.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
        }
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await api.run(() async {
        await tester.pumpWidget(ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const FarmAbookApp()));
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        await tap(find.byIcon(Icons.agriculture).last);
        for (final tab in tabs) {
          expect(find.widgetWithText(Tab, tab), findsOneWidget);
        }

        // The status tab still finds the work the backend calls PAID
        await tap(find.widgetWithText(Tab, tabs[2]));
        expect(find.text('Ramesh'), findsOneWidget);
        expect(find.text(others), findsOneWidget);
        await tap(find.text(paid).first);
        expect(find.text('Ramesh'), findsOneWidget);
        expect(find.text(others), findsNothing);

        await tap(find.widgetWithText(Tab, tabs[1]));
        await tap(find.byTooltip(appTexts.addExpense));
        await tap(find.byIcon(Icons.calendar_today));
        await tap(find.byType(TextButton).last);
        await tap(find.text(fuel).hitTestable());
        await tap(find.text(repair).last);
        await tester.enterText(
            find.widgetWithText(TextFormField, appTexts.enterExpenseAmount),
            '900');
        await tap(find.text(appTexts.saveExpense));
      });

      final saved = jsonDecode(api.sent('POST').single.body);
      expect(saved['type'], 'Repair');
      expect(api.requests.map((r) => r.headers['Accept-Language']).toSet(),
          {language.code});
    });
  }
}
