import 'dart:convert';

import 'package:farmabook/core/pdf/page_pdf.dart';
import 'package:farmabook/features/market/screens/bulk_order_screen.dart';
import 'package:farmabook/features/market/screens/edit_listing_screen.dart';
import 'package:farmabook/features/market/models/listing.dart';
import 'package:farmabook/features/market/screens/listing_screen.dart';
import 'package:farmabook/features/market/screens/market_admin_screen.dart';
import 'package:farmabook/features/market/screens/market_notices_screen.dart';
import 'package:farmabook/features/market/screens/market_profile_screen.dart';
import 'package:farmabook/features/market/screens/order_screen.dart';
import 'package:farmabook/features/market/widgets/market_photo.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:farmabook/features/market/models/region.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_market_api.dart';

void main() {
  late FakeMarketApi api;
  final shared = <String>[];

  setUp(() {
    shared.clear();
    FakeMarketApi.signIn();
    api = FakeMarketApi();
  });

  Future<void> open(WidgetTester tester, Widget page,
      {Size size = const Size(400, 2600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharePdfProvider
            .overrideWithValue((pdf, name) async => shared.add(name)),
        pickMarketPhotoProvider.overrideWithValue((_) async =>
            base64Decode(FakeMarketApi.fixture('file')['image'] as String)),
      ],
      child: MaterialApp(home: page),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('a buyer sees no farm tabs and no selling', (tester) async {
    FakeMarketApi.signIn(roles: ['BUYER']);
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      expect(find.text('Dashboard'), findsNothing);
      expect(find.widgetWithText(Tab, 'Buy'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Sell'), findsNothing);
      // Starts in the buyer's own state
      expect(find.text('Telangana'), findsOneWidget);
      final asked = api.requests
          .lastWhere((r) => r.url.path.endsWith('/availability'));
      expect(asked.url.queryParameters['stateId'], isNotNull);
      // From a crop to its farmers
      await tap(tester, find.text('Rice'));
      expect(find.text('Ramesh Kumar'), findsWidgets);
      expect(
          api.requests
              .lastWhere((r) => r.url.path.endsWith('/listings'))
              .url
              .queryParameters['cropId'],
          isNotNull);
    });
  });

  testWidgets('buying asks for the verification first', (tester) async {
    api.answers['profile'] = {
      ...FakeMarketApi.fixture('profile') as Map<String, dynamic>,
      'verificationStatus': 'NOT_SUBMITTED',
    };
    api.answers['listings/1'] = 'listing';
    await api.run(() async {
      await open(tester, const ListingScreen(id: '1'));
      await tap(tester, find.text('Order'));
      expect(find.text('Get verified first'), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Market profile'));
      expect(find.byType(MarketProfileScreen), findsOneWidget);
      expect(api.changes, isEmpty);
    });
  });

  testWidgets('orders within the limits of the listing', (tester) async {
    api.answers['listings/1'] = 'listing';
    api.answers['orders'] = 'new-order';
    await api.run(() async {
      await open(tester, const ListingScreen(id: '1'));
      await tap(tester, find.text('Order'));
      await tester.enterText(field('Quantity (quintals)'), '1000');
      await tap(tester, find.widgetWithText(ElevatedButton, 'Place order'));
      expect(api.changes, isEmpty);
      await tester.enterText(field('Quantity (quintals)'), '10');
      await tester.pumpAndSettle();
      expect(find.text('₹25,000'), findsOneWidget);
      api.refused['POST orders'] =
          'A price has changed. Please check the order again';
      await tap(tester, find.widgetWithText(ElevatedButton, 'Place order'));
      expect(find.textContaining('A price has changed'), findsOneWidget);
      final line = (api.bodyOf('POST orders')['lines'] as List).single;
      expect(line['quantity'], 10);
      expect(line['price'], 2500);
    });
  });

  testWidgets('a bulk order is split over the farmers that were found',
      (tester) async {
    await api.run(() async {
      await open(
          tester,
          BulkOrderScreen(
              crop: const CropOption(id: 'rice', name: 'Rice'),
              region: Region(
                  state: LocationOption(id: 'place-1', name: 'Telangana'))));
      await tester.enterText(field('Quantity (quintals)'), '60');
      await tap(tester, find.text('Find farmers'));
      expect(find.text('Farmers: 2'), findsOneWidget);
      api.refused['POST orders'] = 'This crop is no longer on sale';
      await tap(tester, find.widgetWithText(ElevatedButton, 'Place order'));
      final lines = api.bodyOf('POST orders')['lines'] as List;
      expect(lines.map((l) => l['quantity']).reduce((a, b) => a + b), 60);
      // Another quantity needs a new search
      await tester.enterText(field('Quantity (quintals)'), '70');
      await tester.pumpAndSettle();
      expect(find.text('Find farmers'), findsOneWidget);
    });
  });

  testWidgets('a farmer confirms the own part of an order', (tester) async {
    api.answers['orders/1'] = 'order_to_confirm';
    await api.run(() async {
      await open(tester, const OrderScreen(id: '1'));
      expect(find.textContaining('Do you still have this crop?'), findsOneWidget);
      await tap(tester, find.text('Confirm'));
      expect(api.changes.single, matches(r'^POST orders/.*/accept$'));
      // Loaded again after the change
      expect(api.requests.where((r) => r.url.path.endsWith('orders/1')).length, 2);
    });
  });

  testWidgets('a buyer pays with a transaction number', (tester) async {
    api.answers['orders/1'] = 'order_to_pay';
    final id = FakeMarketApi.fixture('order_to_pay')['order']['id'];
    await api.run(() async {
      await open(tester, const OrderScreen(id: '1'));
      expect(find.text('farmabook@testbank'), findsOneWidget);
      await tester.enterText(field('Transaction number (UTR)'), 'a b');
      await tap(tester, find.text('I have paid'));
      expect(api.changes, isEmpty);
      await tester.enterText(field('Transaction number (UTR)'), 'UTR123456');
      await tap(tester, find.text('I have paid'));
      expect(api.bodyOf('POST orders/$id/payment'), {'reference': 'UTR123456'});
    });
  });

  testWidgets('each step shows its own button', (tester) async {
    const steps = {
      'order_paid': 'Plan pickup',
      'order_to_hand_over': 'Crop handed over',
      'order_in_transit': 'Everything is right',
      'order_completed': 'Rate',
    };
    for (final MapEntry(key: name, value: button) in steps.entries) {
      api.answers['orders/$name'] = name;
      await api.run(() async {
        await open(tester, OrderScreen(key: ValueKey(name), id: name));
        expect(find.text(button), findsOneWidget, reason: name);
        expect(find.text('Report a problem'),
            name == 'order_completed' ? findsNothing : findsOneWidget);
      });
    }
  });

  testWidgets('delivery is confirmed only after asking', (tester) async {
    api.answers['orders/1'] = 'order_in_transit';
    await api.run(() async {
      await open(tester, const OrderScreen(id: '1'));
      await tap(tester, find.text('Everything is right'));
      expect(api.changes, isEmpty);
      await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(api.changes, isEmpty);
      await tap(tester, find.text('Everything is right'));
      await tap(tester, find.widgetWithText(TextButton, 'Everything is right'));
      expect(api.changes.single, endsWith('/delivered'));
    });
  });

  testWidgets('puts a crop on sale with the suggested price', (tester) async {
    api.answers['listings/1'] = 'listing_own';
    final detail =
        ListingDetail.fromJson(FakeMarketApi.fixture('listing_own'));
    await api.run(() async {
      await open(tester, EditListingScreen(detail: detail));
      await tester.enterText(field('Price per quintal (₹)'), '100');
      await tester.pumpAndSettle();
      expect(find.textContaining('below the support price'), findsOneWidget);
      await tap(tester, find.text('Use this price'));
      expect(find.textContaining('below the support price'), findsNothing);
      await tester.enterText(field('Smallest order (quintals)'), '9999');
      await tap(tester, find.text('Save'));
      expect(api.changes, isEmpty);
      await tester.enterText(field('Smallest order (quintals)'), '5');
      await tap(tester, find.text('Save'));
      final body = api.bodyOf('PUT listings/${detail.listing.id}');
      expect(body['price'], FakeMarketApi.fixture('price')['suggested']);
      expect(body['grade'], 'A');
      expect(body['villageId'], isNull);
    });
  });

  testWidgets('notifications open and are marked as read', (tester) async {
    await api.run(() async {
      await open(tester, const MarketNoticesScreen());
      expect(find.textContaining('ordered your Rice'), findsWidgets);
      expect(api.changes, ['POST notifications/read']);
    });
  });

  testWidgets('an admin checks a payment and sends a payout', (tester) async {
    await api.run(() async {
      await open(tester, const MarketAdminScreen());
      await tap(tester, find.text('Payments to check'));
      await tap(tester, find.text('Money has arrived').first);
      await tap(tester, find.widgetWithText(TextButton, 'Money has arrived'));
      expect(api.changes.single, matches(r'^POST admin/payments/.*/confirm$'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Payouts to send'));
      await tap(tester, find.text('Mark as sent').first);
      await tester.enterText(field('Transaction number (UTR)'), 'BANK12345');
      await tap(tester, find.text('Save'));
      expect(api.changes.last, matches(r'^POST admin/payouts/.*/paid$'));
    });
  });

  testWidgets('shares an invoice of a paid order', (tester) async {
    api.answers['orders/1'] = 'order_completed';
    await api.run(() async {
      await open(tester, const OrderScreen(id: '1'));
      await tester.ensureVisible(find.text('Invoice (PDF)'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Invoice (PDF)'));
        for (var i = 0; i < 100 && shared.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();
      expect(shared.single, matches(r'^Agrivo-\d+\.pdf$'));
    });
  });

  testWidgets('an inspector sees the requests and nothing else',
      (tester) async {
    FakeMarketApi.signIn(roles: ['QUALITY_INSPECTOR']);
    final id =
        FakeMarketApi.fixture('admin_inspections')[0]['listing']['id'];
    api.answers['listings/$id'] = 'listing';
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.text('9155556001'), findsOneWidget);
      expect(find.textContaining('Mallapur'), findsOneWidget);
      // Inspectors do not buy
      await tap(tester, find.text('Rice, Sona Masuri'));
      expect(find.byType(ListingScreen), findsOneWidget);
      expect(find.text('Order'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Report'));
      await tap(tester, find.text('Passed'));
      await tester.enterText(field('Report'), 'Dry and clean');
      await tap(tester, find.text('Save'));
      expect(api.bodyOf('POST admin/inspections/$id')['passed'], isTrue);
    });
  });

  testWidgets('an inspector finds their finished inspections again',
      (tester) async {
    FakeMarketApi.signIn(roles: ['QUALITY_INSPECTOR']);
    await api.run(() async {
      await open(tester, const MainDashboardScreen());
      await tap(tester, find.text('Inspected'));
      expect(find.text('Rice, Sona Masuri'), findsOneWidget);
      expect(find.text('Dry and clean, 12 % moisture'), findsOneWidget);
      expect(find.text('Many are wet'), findsOneWidget);
      expect(find.text('26 Dec 2026'), findsOneWidget);
      // They are all their own
      expect(find.text('Inspector'), findsNothing);
      await tap(tester, find.widgetWithText(ChoiceChip, 'Not passed'));
      final asked = api.requests
          .lastWhere((r) => r.url.path.endsWith('/inspections/done'));
      expect(asked.url.queryParameters, {'page': '0', 'passed': 'false'});
    });
  });

  testWidgets('an admin sees who inspected', (tester) async {
    FakeMarketApi.signIn(roles: ['ADMIN']);
    await api.run(() async {
      await open(tester, const MarketAdminScreen());
      await tap(tester, find.text('Inspections'));
      await tap(tester, find.text('Inspected'));
      expect(find.text('Suresh'), findsOneWidget);
      expect(find.text('–'), findsOneWidget);
    });
  });
}
