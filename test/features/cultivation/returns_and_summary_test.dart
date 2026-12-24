import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/screens/add_crop_return_screen.dart';
import 'package:farmabook/features/cultivation/screens/crop_returns_screen.dart';
import 'package:farmabook/features/cultivation/screens/summary_screen.dart';
import 'package:farmabook/features/cultivation/widgets/surface_card.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  final year = financialYearOf(DateTime.now());
  final label = financialYearLabel(year);
  final today = apiDate(DateTime.now());
  late FakeFarmApi api;
  setUp(() {
    FakeFarmApi.signIn();
    api = FakeFarmApi()
      ..addParcel('p1')
      ..addCycle('c1', 'p1', 'Rice', 'KHARIF', 1.41, year)
      ..addCycle('c2', 'p1', 'Mango', 'YEARLY', 1.64, year);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String field, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, field), text);

  Future<void> addRiceReturn(WidgetTester tester) async {
    await tap(tester, find.text('Crop'));
    await tap(tester, find.text('Rice · Kharif · Kothur · Survey 12/A').last);
    await enter(tester, 'Amount received (₹)', '5000');
    await enter(tester, 'Quantity (optional)', '12.5');
    await tap(tester, find.text('Save return'));
  }

  test('amounts and money', () {
    expect(formatMoney(-1234567.5), '-₹12,34,567.5');
    expect(parseAmount(' 10.256 '), 10.26);
    expect(parseAmount('0'), isNull);
    expect(parseAmount('0', min: 0), 0);
    expect([null, '', 'x', '100000000'].map(parseAmount), everyElement(isNull));
  });

  testWidgets('a return is saved and listed', (tester) async {
    await api.run(() async {
      await api.open(tester, const CropReturnsScreen());
      await tap(tester, find.text('Add return'));
      await addRiceReturn(tester);
    });
    expect(api.sent('POST').single.url.path, '/api/crop-returns');
    expect(api.bodyOf('POST'),
        {'cycleId': 'c1', 'date': today, 'amount': 5000, 'quantity': 12.5});
    expect(find.byType(AddCropReturnScreen), findsNothing);
    expect(find.textContaining('Quantity 12.5'), findsOneWidget);
    expect(find.text('₹5,000'), findsNWidgets(2)); // total and card
  });

  testWidgets('a return needs a crop and an amount', (tester) async {
    await api.run(() async {
      await api.open(tester, AddCropReturnScreen(year: year));
      await tap(tester, find.text('Save return'));
      expect(find.text('Enter a valid amount'), findsOneWidget);
      await enter(tester, 'Amount received (₹)', '0'); // kept, not sold
      await tap(tester, find.text('Save return'));
      expect(find.text('Please select the crop'), findsOneWidget);
    });
    expect(api.sent('POST'), isEmpty);
  });

  testWidgets('a return is removed after confirming', (tester) async {
    api.addReturn('r1', 'c1', 700, today);
    await api.run(() async {
      await api.open(tester, const CropReturnsScreen());
      await tap(tester, find.byTooltip('Remove return'));
      await tap(tester, find.text('Remove'));
    });
    expect(api.sent('DELETE').single.url.path, '/api/crop-returns/r1');
    expect(find.text('No returns recorded for $label.'), findsOneWidget);
  });

  testWidgets('the summary shows profit by year and crop', (tester) async {
    api
      ..addInvestment('i1', 'c1', 1000, today, unpaid: 400)
      ..addInvestment('i2', 'c2', 500, today, unpaid: 0)
      ..addInvestment('i3', 'c1', 300, '${year - 1}-05-01')
      ..addReturn('r1', 'c1', 1800, today, quantity: 20);
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}));
      expect(find.text('₹300'), findsOneWidget); // profit
      expect(find.text('20.0%'), findsOneWidget);
      expect(find.text('₹400 still to pay'), findsOneWidget);
      expect(
          find.text('₹600 better than ${financialYearLabel(year - 1)}'),
          findsOneWidget);
      expect(find.text('Crops by profit, $label'), findsOneWidget);
      expect(find.text('₹800'), findsOneWidget); // Rice this year
      expect(find.text('-₹500'), findsNWidgets(2)); // Mango, both lists
      expect(find.text('Crops by profit, all years'), findsOneWidget);
      expect(find.text('Investment'), findsOneWidget); // chart

      await tap(tester, find.byIcon(Icons.arrow_drop_down));
      await tap(tester, find.text(financialYearLabel(year - 1)).last);
      expect(find.text('-100.0%'), findsOneWidget);
    });
  });

  testWidgets('best and lowest crops do not repeat each other', (tester) async {
    for (var i = 0; i < 7; i++) {
      api
        ..addCycle('x$i', 'p1', 'Crop$i', 'RABI', 1, year)
        ..addReturn('r$i', 'x$i', 100 * (i + 1), today);
    }
    await api.run(() => api.open(tester, const SummaryScreen()));
    expect(find.text('Best crops, $label'), findsOneWidget);
    expect(find.text('Lowest crops, $label'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      expect(find.text('Crop$i'), findsNWidgets(2)); // this year and all years
    }
  });

  testWidgets('the summary explains when there is nothing, or no connection',
      (tester) async {
    api.failures['/cultivation-reports/overview'] = (500, 'down');
    await api.run(() async {
      await api.open(tester, const SummaryScreen());
      expect(find.text('Something went wrong (500)'), findsOneWidget);
      api.failures.clear();
      await tap(tester, find.text('Try again'));
    });
    expect(find.textContaining('Nothing recorded for $label'), findsOneWidget);
  });

  testWidgets('the cards open the tabs and follows changes made in them',
      (tester) async {
    api.addInvestment('i1', 'c1', 2000, today);
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}));
      expect(find.text('-100.0%'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(SurfaceCard, 'Investments'));
      await tap(tester, find.widgetWithText(SurfaceCard, 'Investments'));
      expect(find.text('All investments'), findsOneWidget);
      await tap(tester, find.widgetWithText(Tab, 'Summary'));

      await tester.ensureVisible(find.widgetWithText(SurfaceCard, 'Returns').first);
      await tap(tester, find.widgetWithText(SurfaceCard, 'Returns').first);
      await tap(tester, find.byTooltip('Add return'));
      await addRiceReturn(tester);
      await tap(tester, find.widgetWithText(Tab, 'Summary'));
    });
    expect(find.text('₹3,000'), findsWidgets); // profit
    expect(find.text('150.0%'), findsOneWidget);
    expect(find.text('₹5,000'), findsOneWidget);
  });

  testWidgets('one year applies to every tab', (tester) async {
    api
      ..addInvestment('old', 'c1', 999, '${year - 1}-05-01')
      ..addReturn('r-old', 'c1', 1500, '${year - 1}-11-01');
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}));
      await tap(tester, find.byIcon(Icons.arrow_drop_down));
      await tap(tester, find.text(financialYearLabel(year - 1)).last);
      await tap(tester, find.widgetWithText(Tab, 'Investments'));
      expect(find.text('Seeds'), findsOneWidget);
      await tap(tester, find.widgetWithText(Tab, 'Returns'));
      expect(find.text('All returns'), findsOneWidget);
      await tap(tester, find.widgetWithText(Tab, 'Crops'));
      expect(find.text('No crops recorded for ${financialYearLabel(year - 1)}.'),
          findsOneWidget);
    });
  });

  testWidgets('screens fit a small phone', (tester) async {
    api
      ..addInvestment('i1', 'c1', 98765432.55, today)
      ..addReturn('r1', 'c1', 12345678.25, today, quantity: 123456)
      ..addReturn('r2', 'c2', 99999999, today, description: 'Sold at market');
    const size = Size(320, 568);
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}),
          size: size);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
    await tester.pumpWidget(const SizedBox());
    await api.run(() async {
      await api.open(tester, const CropReturnsScreen(), size: size);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
