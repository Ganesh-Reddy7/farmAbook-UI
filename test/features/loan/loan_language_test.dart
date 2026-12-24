import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_farm_api.dart';

void main() {
  tearDown(() => useLanguage(AppLanguage.english));

  for (final (language, tabs, lent, principal, interest) in [
    (AppLanguage.english, ['Lent', 'Debt', 'Maturity'], 'Lent loans',
        'Principal ₹900', 'Interest ₹100'),
    (AppLanguage.telugu, ['ఇచ్చినవి', 'తీసుకున్నవి', 'గడువు'], 'ఇచ్చిన అప్పులు',
        'అసలు ₹900', 'వడ్డీ ₹100'),
    (AppLanguage.hindi, ['दिया', 'लिया', 'मियाद'], 'दिए हुए कर्ज़',
        'मूलधन ₹900', 'ब्याज ₹100'),
  ]) {
    testWidgets('loans are shown in ${language.name}', (tester) async {
      tester.view.physicalSize = const Size(320, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FakeFarmApi.signIn();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', language.code);
      final api = FakeFarmApi()..addLoan(1, 'Suresh', 5000, lent: true);
      api.loanPayments.add({
        'id': 1,
        'loan': 1,
        'amount': 1000,
        'principalPaid': 900,
        'interestPaid': 100,
        'paymentDate': '2026-05-01',
      });
      await api.run(() async {
        await tester.pumpWidget(ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const FarmAbookApp()));
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.account_balance));
        await tester.pumpAndSettle();
        for (final tab in tabs) {
          expect(find.widgetWithText(Tab, tab), findsOneWidget);
        }
        expect(find.text(lent), findsOneWidget);
        await tester.tap(find.text('Suresh'));
        await tester.pumpAndSettle();
        expect(find.text('$principal | $interest'), findsOneWidget);
      });
      expect(api.requests.map((r) => r.headers['Accept-Language']).toSet(),
          {language.code});
    });
  }
}
