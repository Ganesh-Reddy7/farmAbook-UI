import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/features/cultivation/data/crop_catalog_service.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_farm_api.dart';

void main() {
  tearDown(() => useLanguage(AppLanguage.english));

  test('the local name is used only when it is in the chosen language', () {
    expect(cropNameFrom('Cotton', 'పత్తి'), 'Cotton');
    useLanguage(AppLanguage.telugu);
    expect(cropNameFrom('Cotton', 'పత్తి'), 'పత్తి');
    expect(cropNameFrom('Cotton', 'कपास'), 'Cotton');
    expect(cropNameFrom('Cotton', null), 'Cotton');
    useLanguage(AppLanguage.hindi);
    expect(cropNameFrom('Cotton', 'कपास'), 'कपास');
  });

  test('new crop categories keep the name of the backend', () {
    useLanguage(AppLanguage.telugu);
    String label(String name) =>
        CropCategory(id: '1', name: name).label(appTexts);
    expect(label('Cereals'), 'ధాన్యాలు');
    expect(label('Mushrooms'), 'Mushrooms');
  });

  test('crops are found by their Telugu and by their English name', () async {
    FakeFarmApi.signIn();
    useLanguage(AppLanguage.telugu);
    await FakeFarmApi().run(() async {
      final service = CropCatalogService();
      Future<List<String>> find(String text) async =>
          [for (final crop in await service.search(text)) crop.name];
      expect(await find('మొక్క'), ['మొక్కజొన్న']);
      expect(await find('ric'), ['వరి']);
      expect(await find('గోధుమ'), isEmpty);
    });
  });

  testWidgets('the dashboard and its crop names follow the language',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FakeFarmApi.signIn();
    final prefs = await SharedPreferences.getInstance();
    final year = financialYearOf(DateTime.now());
    final api = FakeFarmApi()
      ..addParcel('p1')
      ..addCycle('c1', 'p1', 'Cotton', 'KHARIF', 2, year, localName: 'పత్తి');
    final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(container.dispose);
    await api.run(() async {
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const FarmAbookApp()));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crops'));
      await tester.pumpAndSettle();
      expect(find.text('Cotton · పత్తి'), findsOneWidget);
      expect(find.text('1 crop · 2 acres'), findsOneWidget);

      container
          .read(appSettingsProvider.notifier)
          .setLanguage(AppLanguage.telugu);
      await tester.pumpAndSettle();
      expect(find.text('పత్తి'), findsOneWidget);
      expect(find.text('1 పంట · 2 ఎకరాలు'), findsOneWidget);
      expect(find.text('ఖరీఫ్'), findsWidgets);
      expect(find.text('Kharif'), findsNothing);
    });
  });
}
