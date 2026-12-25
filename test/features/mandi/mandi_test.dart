import 'package:farmabook/features/mandi/models/mandi_price.dart';
import 'package:farmabook/features/mandi/screens/commodity_screen.dart';
import 'package:farmabook/features/mandi/screens/mandi_screen.dart';
import 'package:farmabook/features/mandi/widgets/price_trend_chart.dart';
import 'package:farmabook/features/market/screens/edit_listing_screen.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_market_api.dart';

void main() {
  late FakeMarketApi api;
  final paddy = FakeMarketApi.fixture('../mandi/commodity')['commodity']['id'];

  setUp(() {
    FakeMarketApi.signIn();
    api = FakeMarketApi()
      ..answers.addAll({
        'mandi/overview': '../mandi/overview',
        'mandi/commodities/$paddy': '../mandi/commodity',
        'mandi/commodities/$paddy/trend': '../mandi/trend',
      });
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester
        .pumpWidget(ProviderScope(child: MaterialApp(home: page)));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Map<String, String> lastQuery(String path) => api.requests
      .lastWhere((r) => r.url.path.endsWith(path))
      .url
      .queryParameters;

  test('only a price below the support price is reported', () {
    CommodityDetail detail(double? average, double? msp) => CommodityDetail(
        commodity: CommodityPrice(
            id: '1', name: 'Rice', englishName: 'Rice', average: average),
        msp: msp);
    expect(detail(2300, 2441).belowSupport, 141);
    expect(detail(2441, 2441).belowSupport, isNull);
    expect(detail(2300, null).belowSupport, isNull);
    expect(detail(null, 2441).belowSupport, isNull);
  });

  testWidgets('followed crops come first and the list can be searched',
      (tester) async {
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      // Starts in the user's own state
      expect(lastQuery('mandi/overview')['stateId'], isNotNull);
      expect(find.text('My crops'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Paddy(Common)')).dy,
          lessThan(tester.getTopLeft(find.text('All crops')).dy));
      await tester.enterText(find.byType(TextFormField), 'onion');
      await tester.pumpAndSettle();
      expect(find.text('Onion'), findsOneWidget);
      expect(find.text('Paddy(Common)'), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No crop with this name'), findsOneWidget);
    });
  });

  testWidgets('says why there are no prices', (tester) async {
    api.answers['mandi/overview'] = {'updatedOn': null, 'commodities': []};
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      expect(find.textContaining('No prices have arrived yet'), findsOneWidget);
    });
  });

  testWidgets('shows markets, trend and support price of a crop',
      (tester) async {
    await api.run(() async {
      await open(tester, CommodityScreen(id: paddy));
      expect(find.text('Support price (MSP)'), findsOneWidget);
      expect(find.text('₹2,441'), findsOneWidget);
      expect(find.byType(PriceTrendChart), findsOneWidget);
      expect(lastQuery('/trend')['days'], '30');
      await tap(tester, find.text('90 days'));
      expect(lastQuery('/trend')['days'], '90');
      // The trend of a single market
      final market =
          FakeMarketApi.fixture('../mandi/commodity')['markets'][0];
      await tap(tester, find.text('All markets'));
      await tap(tester,
          find.text('${market['market']}, ${market['district']}').last);
      expect(lastQuery('/trend')['marketId'], market['marketId']);
      await tap(tester, find.text('Remove from my crops'));
      expect(api.changes, ['DELETE mandi/commodities/$paddy/follow']);
    });
  });

  testWidgets('a single day has no trend yet', (tester) async {
    api.answers['mandi/commodities/$paddy/trend'] = [
      (FakeMarketApi.fixture('../mandi/trend') as List).first
    ];
    await api.run(() async {
      await open(tester, CommodityScreen(id: paddy));
      expect(find.byType(PriceTrendChart), findsNothing);
      expect(find.textContaining('prices of two days'), findsOneWidget);
    });
  });

  testWidgets('a farmer can sell the crop from here', (tester) async {
    await api.run(() async {
      await open(tester, CommodityScreen(id: paddy));
      await tap(tester, find.text('Sell in E-Market'));
      expect(
          tester
              .widget<EditListingScreen>(find.byType(EditListingScreen))
              .crop!
              .id,
          FakeMarketApi.fixture('../mandi/commodity')['commodity']['cropId']);
    });
  });

  testWidgets('a buyer has the market and the prices', (tester) async {
    FakeMarketApi.signIn(roles: ['BUYER']);
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .items
              .map((i) => i.label),
          ['E-Market', 'Mandi']);
      await tap(tester, find.text('Mandi'));
      expect(find.byType(MandiScreen), findsOneWidget);
      await tap(tester, find.text('Paddy(Common)'));
      expect(find.text('Sell in E-Market'), findsNothing);
    });
  });
}
