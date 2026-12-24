import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/crop_cycle.dart';
import 'package:farmabook/features/cultivation/screens/add_crop_cycle_screen.dart';
import 'package:farmabook/features/cultivation/screens/crop_cycles_screen.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  final year = financialYearOf(DateTime.now());
  final season = Season.around(DateTime.now());
  late FakeFarmApi api;
  setUp(() {
    FakeFarmApi.signIn();
    api = FakeFarmApi()..addParcel('p1');
  });

  test('the year runs from April to March', () {
    expect(financialYearOf(DateTime(2027, 3, 31)), 2026);
    expect(financialYearOf(DateTime(2027, 4, 1)), 2027);
    expect(financialYearLabel(2026), '2026-27');
    expect(financialYearLabel(2099), '2099-00');
    expect([0, 100, 1.64, 10.5].map(formatNumber), ['0', '100', '1.64', '10.5']);
  });

  /// Fills in the land, crop and area, then taps save.
  Future<void> fillAndSave(WidgetTester tester, String area) async {
    await tester.tap(find.text('Land'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kothur · Survey 12/A').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ric');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsNothing);
    await tester.tap(find.text('Rice'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, area);
    await tester.tap(find.text('Save crop'));
    await tester.pumpAndSettle();
  }

  testWidgets('adding a crop saves it and shows it in the list', (tester) async {
    await api.run(() async {
      await api.open(tester, const CropCyclesScreen());
      await tester.tap(find.text('Add crop'));
      await tester.pumpAndSettle();
      await fillAndSave(tester, '1.5');
    });
    expect(api.sent('POST').single.url.path,
        '/api/parcelCropCycle/parcels/p1/crop-cycles');
    expect(api.bodyOf('POST'), {
      'cropId': 'crop-Rice',
      'year': year,
      'season': season.code,
      'area': 1.5,
    });
    expect(find.byType(AddCropCycleScreen), findsNothing);
    expect(find.text('Crop saved'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
  });

  testWidgets('using more land than is free needs confirming', (tester) async {
    api.addCycle('c1', 'p1', 'Maize', 'YEARLY', 2, year);
    await api.run(() async {
      await api.open(tester, AddCropCycleScreen(year: year));
      await fillAndSave(tester, '1.5');
      expect(find.text('1.05 of 3.05 acres free this season'), findsOneWidget);
      expect(find.text('Not enough free land'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.sent('POST'), isEmpty);
      await tester.tap(find.text('Save crop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save anyway'));
      await tester.pumpAndSettle();
    });
    expect(api.sent('POST'), hasLength(1));
  });

  testWidgets('saving the same crop again warns that it replaces the first',
      (tester) async {
    api.addCycle('c1', 'p1', 'Rice', season.code, 3, year);
    await api.run(() async {
      await api.open(tester, AddCropCycleScreen(year: year));
      await fillAndSave(tester, '3.05');
    });
    expect(find.text('Replace this crop?'), findsOneWidget);
    // Its own land counts as free, so there is no second warning
    expect(find.textContaining('acres are free'), findsNothing);
    expect(api.sent('POST'), isEmpty);
  });

  testWidgets('land of unknown size gives no false warning', (tester) async {
    api.parcels.single['areaInAcres'] = null;
    await api.run(() async {
      await api.open(tester, AddCropCycleScreen(year: year));
      await fillAndSave(tester, '1.5');
    });
    expect(api.sent('POST'), hasLength(1));
  });

  testWidgets('a failed save keeps the form and shows why', (tester) async {
    api.failures['/parcelCropCycle/parcels/p1/crop-cycles'] =
        (403, 'ACCESS_DENIED');
    await api.run(() async {
      await api.open(tester, AddCropCycleScreen(year: year));
      await fillAndSave(tester, '1.5');
    });
    expect(find.text('Could not check how much land is free'), findsOneWidget);
    expect(find.text('You do not have access to this'), findsOneWidget);
    expect(find.text('Save crop'), findsOneWidget);
  });

  testWidgets('without land the form asks for it first', (tester) async {
    api.parcels.clear();
    await api.run(() => api.open(tester, AddCropCycleScreen(year: year)));
    expect(find.text('Add land'), findsOneWidget);
    expect(find.text('Save crop'), findsNothing);
  });

  testWidgets('crops can be browsed by category', (tester) async {
    await api.run(() async {
      await api.open(tester, AddCropCycleScreen(year: year));
      await tester.tap(find.text('Crop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cereals'));
      await tester.pumpAndSettle();
      expect(find.text('Maize'), findsOneWidget);
      await tester.binding.handlePopRoute(); // back to the categories
      await tester.pumpAndSettle();
      expect(find.text('Cereals'), findsOneWidget);
      expect(find.text('Maize'), findsNothing);
    });
  });

  testWidgets('the list filters by season and year and removes a crop',
      (tester) async {
    api
      ..addCycle('c1', 'p1', 'Rice', 'KHARIF', 1.41, year, localName: 'వరి')
      ..addCycle('c2', 'gone', 'Mango', 'YEARLY', 1.64, year);
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}));
      await tester.tap(find.widgetWithText(Tab, 'Crops'));
      await tester.pumpAndSettle();
      expect(find.text('2 crops · 3.05 acres'), findsOneWidget);
      expect(find.text('Rice · వరి'), findsOneWidget);
      expect(find.text('Kharif · 1.41 acres · Sown 5 Jul 2026'), findsOneWidget);
      expect(find.text('Invested ₹1,23,456'), findsNWidgets(2));
      expect(find.text('Land no longer in your list'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Kharif'));
      await tester.pumpAndSettle();
      expect(find.text('Mango'), findsNothing);

      await tester.tap(find.byTooltip('Remove crop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(api.sent('DELETE').single.url.path,
          '/api/parcelCropCycle/crop-cycles/c1');
      expect(find.text('No Kharif crops recorded for ${financialYearLabel(year)}.'),
          findsOneWidget);

      await tester.tap(find.text(financialYearLabel(year)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(financialYearLabel(year - 1)));
      await tester.pumpAndSettle();
    });
    expect(
        api.requests
            .where((r) => r.url.path == '/api/parcelCropCycle/farmer/crop-cycles')
            .last
            .url
            .queryParameters,
        {'year': '${year - 1}'});
  });

  testWidgets('screens fit a small phone', (tester) async {
    api.addCycle('c1', 'p1', 'Rice', 'KHARIF', 1.41, year);
    await api.run(() async {
      await api.open(tester, const CropCyclesScreen(),
          size: const Size(320, 568));
      expect(find.text('Rice'), findsOneWidget);
      await tester.tap(find.byTooltip('Add crop'));
      await tester.pumpAndSettle();
      expect(find.text('Land'), findsOneWidget);
    });
    expect(tester.takeException(), isNull);
  });
}
