import 'package:farmabook/features/land/screens/add_parcel_screen.dart';
import 'package:farmabook/features/land/screens/parcels_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  late FakeFarmApi api;
  setUp(() {
    FakeFarmApi.signIn();
    api = FakeFarmApi();
  });

  Future<void> choose(WidgetTester tester, String hint, String option) async {
    await tester.tap(find.text(hint));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('adding land sends the village, area and unit', (tester) async {
    await api.run(() async {
      await api.open(tester, const ParcelsScreen());
      expect(find.text('No land added yet.'), findsOneWidget);
      await tester.tap(find.text('Add land'));
      await tester.pumpAndSettle();

      await choose(tester, 'Select state', 'Telangana');
      await choose(tester, 'Select district', 'District s1');
      await choose(tester, 'Select sub-district', 'Shamshabad');
      await choose(tester, 'Select village', 'Kothur');
      await tester.enterText(find.byType(TextFormField).at(0), '2.5');
      await choose(tester, 'Acres', 'Guntha');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Survey number (optional)'), '12/A');
      await tester.tap(find.text('Save land'));
      await tester.pumpAndSettle();
    });
    expect(api.sent('POST').single.url.path, '/api/parcels/createParcel');
    expect(api.bodyOf('POST'), {
      'villageId': 'v1',
      'area': 2.5,
      'areaUnit': 'GUNTHA',
      'surveyNumber': '12/A',
    });
    expect(find.byType(AddParcelScreen), findsNothing);
    expect(find.text('Kothur · Survey 12/A'), findsOneWidget);
    expect(find.text('3.05 acres · Owned · Rangareddy'), findsOneWidget);
  });

  testWidgets('missing details are not sent', (tester) async {
    await api.run(() async {
      await api.open(tester, const AddParcelScreen());
      await tester.tap(find.text('Save land'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the area, at least 0.01'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), '1');
      await tester.tap(find.text('Save land'));
      await tester.pumpAndSettle();
      expect(find.text('Please select the village'), findsOneWidget);
    });
    expect(api.sent('POST'), isEmpty);
  });

  testWidgets('changing the state clears the levels below', (tester) async {
    await api.run(() async {
      await api.open(tester, const AddParcelScreen());
      await choose(tester, 'Select state', 'Telangana');
      await choose(tester, 'Select district', 'District s1');
      await choose(tester, 'Telangana', 'Punjab');
      expect(find.text('District s1'), findsNothing);
      expect(find.text('Select district'), findsOneWidget);
      expect(find.text('Select district first'), findsOneWidget);
    });
  });

  testWidgets('units follow the state', (tester) async {
    await api.run(() async {
      await api.open(tester, const AddParcelScreen());
      await choose(tester, 'Select state', 'Punjab');
      await choose(tester, 'Acres', 'Kanal');
      // Kanal is not known in Telangana, so the unit goes back to acres
      await choose(tester, 'Punjab', 'Telangana');
      expect(find.text('Kanal'), findsNothing);
      await tester.tap(find.text('Acres'));
      await tester.pumpAndSettle();
      expect(find.text('Guntha'), findsWidgets);
      expect(find.text('Kanal'), findsNothing);
    });
  });

  testWidgets('without the unit list the common units still work',
      (tester) async {
    api.failures['/parcels/area-units'] = (500, 'down');
    await api.run(() async {
      await api.open(tester, const AddParcelScreen());
      await choose(tester, 'Select state', 'Punjab');
      await choose(tester, 'Acres', 'Cents');
      expect(find.text('Cents'), findsOneWidget);
    });
  });

  testWidgets('land is removed only after confirming', (tester) async {
    api.addParcel('p1', acres: null);
    await api.run(() async {
      await api.open(tester, const ParcelsScreen());
      expect(find.textContaining('Size in acres unknown'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove land'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.sent('DELETE'), isEmpty);

      await tester.tap(find.byTooltip('Remove land'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
    });
    expect(api.sent('DELETE').single.url.path, '/api/parcels/parcels/p1');
    expect(find.text('No land added yet.'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    api.addParcel('p1');
    api.failures['/parcels/getParcels'] = (403, 'ACCESS_DENIED');
    await api.run(() async {
      await api.open(tester, const ParcelsScreen());
      expect(find.text('You do not have access to this'), findsOneWidget);
      api.failures.clear();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
    });
    expect(find.text('Kothur · Survey 12/A'), findsOneWidget);
  });
}
