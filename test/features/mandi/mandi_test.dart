import 'dart:io';

import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/features/cultivation/screens/add_crop_cycle_screen.dart';
import 'package:farmabook/features/mandi/models/mandi_price.dart';
import 'package:farmabook/features/mandi/screens/commodity_screen.dart';
import 'package:farmabook/features/mandi/screens/mandi_screen.dart';
import 'package:farmabook/features/mandi/widgets/crop_picture.dart';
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

  test('the change in percent is of the price before', () {
    expect(percentChange(110, 10), 10);
    expect(percentChange(90, -10), -10);
    expect(percentChange(100, null), isNull);
    expect(percentChange(10, 10), isNull);
  });

  test('crops get the right picture, and every picture exists', () {
    const expected = {
      'Tomato': 'tomato',
      'Sweet Potato': 'sweet_potato',
      'Onion Green': 'leafy',
      'Paddy(Common)': 'grain',
      'Rice(Fine/Superfine/Grade A)': 'rice',
      'Pineapple': 'pineapple',
      'Custard Apple(Sharifa)': 'plant',
      'Water Melon': 'watermelon',
      'Cauliflower': 'broccoli',
      'Sunflower/Sunflower Seed': 'sunflower',
      'Black Gram(Urd Beans)(Whole)': 'beans',
      'Corriander seed': 'plant',
      'Coriander(Leaves)': 'herb',
      'Coconut Oil': 'plant',
      'Something new': 'plant',
    };
    expected.forEach((name, picture) {
      expect(cropPictureOf(name), picture, reason: name);
      expect(File('assets/crops/$picture.png').existsSync(), isTrue);
    });
  });

  testWidgets('shows the biggest changes and can show only falling prices',
      (tester) async {
    Map<String, dynamic> crop(String name, int markets, int price, int? change) => {
          'id': name,
          'name': name,
          'displayName': name,
          'cropId': null,
          'markets': markets,
          'lowest': price - 100,
          'average': price,
          'highest': price + 100,
          'change': change,
          'lastDate': '2026-12-26',
          'followed': false,
        };
    api.answers['mandi/overview'] = {
      'updatedOn': '2026-12-26',
      'commodities': [
        crop('Onion', 40, 1100, 100),
        crop('Tomato', 40, 800, -200),
        crop('Garlic', 1, 9000, 3000), // a single market
        crop('Wheat', 40, 2500, 2), // hardly any change
        crop('Maize', 40, 2200, null),
      ]
    };
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      expect(find.text('Biggest changes'), findsOneWidget);
      expect(find.text('Onion'), findsNWidgets(2));
      expect(find.text('Garlic'), findsOneWidget);
      expect(find.text('Wheat'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Tomato').first).dx,
          lessThan(tester.getTopLeft(find.text('Onion').first).dx));
      expect(find.text('₹200 (20.0%)'), findsNWidgets(2));
      await tap(tester, find.text('Falling 1'));
      expect(find.text('Tomato'), findsOneWidget);
      expect(find.text('Onion'), findsNothing);
      await tap(tester, find.text('All 5'));
      expect(find.text('Maize'), findsOneWidget);
    });
  });

  testWidgets('the crops can be searched', (tester) async {
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      // Starts in the user's own state
      expect(lastQuery('mandi/overview')['stateId'], isNotNull);
      await tester.enterText(find.byType(TextFormField), 'onion');
      await tester.pumpAndSettle();
      expect(find.text('Onion'), findsOneWidget);
      expect(find.text('Paddy(Common)'), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No crop with this name'), findsOneWidget);
    });
  });

  testWidgets('favorites have their own section, also without a price',
      (tester) async {
    final overview = FakeMarketApi.fixture('../mandi/overview');
    overview['followedWithoutPrice'] = [
      {'id': 'apple', 'name': 'Apple', 'markets': 0, 'followed': true}
    ];
    api.answers['mandi/overview'] = overview;
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      await tap(tester, find.text('Favorites'));
      expect(find.text('Paddy(Common)'), findsOneWidget);
      expect(find.text('Maize'), findsNothing);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('No recent price in this region'), findsOneWidget);
      await tap(tester, find.byIcon(Icons.star_rounded).first);
      expect(api.changes, ['DELETE mandi/commodities/$paddy/follow']);
    });
  });

  testWidgets('a star on the card adds a favorite', (tester) async {
    await api.run(() async {
      await open(tester, const Scaffold(body: MandiScreen()));
      await tap(tester, find.byIcon(Icons.star_outline_rounded).first);
      expect(api.changes.single, startsWith('PUT mandi/commodities/'));
      expect(api.requests.last.url.path, endsWith('mandi/overview'));
    });
  });

  Map<String, dynamic> cycle(String id, String crop, String name) => {
        'cycleId': id, 'parcelId': 'p', 'year': 2026, 'season': 'KHARIF', //
        'cropId': crop, 'cropName': name,
      };

  testWidgets('my crops are those sown this year', (tester) async {
    final overview = FakeMarketApi.fixture('../mandi/overview');
    for (final c in overview['commodities']) {
      if (c['name'] == 'Cotton') c['farmCropIds'] = ['diploid', 'tetraploid'];
    }
    api.answers['mandi/overview'] = overview;
    api.answers['parcelCropCycle/farmer/crop-cycles'] = [
      cycle('1', 'diploid', 'Diploid Cotton'),
      cycle('2', 'diploid', 'Diploid Cotton'), // on another parcel
      cycle('3', 'bamboo', 'Bamboo'),
    ];
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      await tap(tester, find.text('Mandi'));
      await tap(tester, find.text('My crops'));
      expect(lastQuery('crop-cycles')['year'],
          '${financialYearOf(DateTime.now())}');
      expect(find.text('Cotton'), findsOneWidget);
      expect(find.text('Bamboo'), findsOneWidget);
      expect(find.text('No recent price in this region'), findsOneWidget);
      expect(find.text('Maize'), findsNothing);
    });
  });

  testWidgets('offers to add a crop when none is sown', (tester) async {
    api.answers['parcelCropCycle/farmer/crop-cycles'] = [];
    api.answers['parcels/getParcels'] = [];
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      await tap(tester, find.text('Mandi'));
      await tap(tester, find.text('My crops'));
      await tap(tester, find.text('Add crop'));
      expect(find.byType(AddCropCycleScreen), findsOneWidget);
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
      expect(find.text('₹23.13 per kg'), findsOneWidget);
      expect(find.text('Best price'), findsOneWidget);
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
      await tap(tester, find.text('Remove from favorites'));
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
      expect(find.text('My crops'), findsNothing);
      await tap(tester, find.text('Paddy(Common)'));
      expect(find.text('Sell in E-Market'), findsNothing);
    });
  });
}
