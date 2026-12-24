import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/screens/add_investment_screen.dart';
import 'package:farmabook/features/cultivation/screens/investment_detail_screen.dart';
import 'package:farmabook/features/cultivation/screens/investments_screen.dart';
import 'package:farmabook/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  final year = financialYearOf(DateTime.now());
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

  Future<void> enter(WidgetTester tester, String label, String text,
          {int index = 0}) =>
      tester.enterText(
          find.widgetWithText(TextFormField, label).at(index), text);

  Future<void> chooseRice(WidgetTester tester) async {
    await tap(tester, find.text('Crop'));
    await tap(tester, find.text('Rice · Kharif · Kothur · Survey 12/A').last);
  }

  testWidgets('an expense is saved and shown as paid', (tester) async {
    await api.run(() async {
      await api.open(tester, const InvestmentsScreen());
      await tap(tester, find.text('Add investment'));
      await chooseRice(tester);
      await enter(tester, 'What was it for?', 'Fertiliser');
      await enter(tester, 'Amount (₹)', '1250.50');
      await tap(tester, find.text('Already paid'));
      await tap(tester, find.text('Save investment'));
    });
    final request = api.sent('POST').single;
    expect(request.url.path, '/api/investments');
    expect(request.url.queryParameters, {'amount': '1250.5'});
    expect(api.bodyOf('POST'), {
      'cycleId': 'c1',
      'description': 'Fertiliser',
      'date': today,
      'paid': true,
    });
    expect(find.byType(AddInvestmentScreen), findsNothing);
    expect(find.text('Fertiliser'), findsOneWidget);
    expect(find.text('Paid'), findsNWidgets(2)); // total and card
  });

  testWidgets('wages are added up from the workers', (tester) async {
    await api.run(() async {
      await api.open(tester, AddInvestmentScreen(year: year));
      await tap(tester, find.text('Workers'));
      await chooseRice(tester);
      await enter(tester, 'What was it for?', 'Weeding');
      await enter(tester, 'Name', 'Ravi');
      await enter(tester, 'Wage (₹)', '500');
      await tap(tester, find.text('Add worker'));
      await tap(tester, find.text('Add worker'));
      await enter(tester, 'Name', 'Sita', index: 2);
      await enter(tester, 'Wage (₹)', '300', index: 2);
      await tap(tester, find.byTooltip('Remove worker 2'));
      expect(find.text('Total wages ₹800'), findsOneWidget);
      await tap(tester, find.text('Save investment'));
    });
    expect(api.sent('POST').single.url.path,
        '/api/investments/create-with-workers');
    expect(api.bodyOf('POST')['workers'], [
      {'name': 'Ravi', 'role': '', 'wage': 500},
      {'name': 'Sita', 'role': '', 'wage': 300},
    ]);
  });

  testWidgets('missing details are not sent', (tester) async {
    await api.run(() async {
      await api.open(tester, AddInvestmentScreen(year: year));
      await enter(tester, 'Amount (₹)', '0');
      await tap(tester, find.text('Save investment'));
      expect(find.text('Enter what it was for'), findsOneWidget);
      expect(find.text('Enter a valid amount'), findsOneWidget);
      await enter(tester, 'What was it for?', 'Seeds');
      await enter(tester, 'Amount (₹)', '10');
      await tap(tester, find.text('Save investment'));
      expect(find.text('Please select the crop'), findsOneWidget);
    });
    expect(api.sent('POST'), isEmpty);
  });

  testWidgets('a year without crops offers to add one', (tester) async {
    api.cycles.clear();
    await api.run(() => api.open(tester, AddInvestmentScreen(year: year)));
    expect(find.text('No crops recorded for ${financialYearLabel(year)}.'),
        findsOneWidget);
    expect(find.text('Add crop'), findsOneWidget);
  });

  testWidgets('totals and spending by crop', (tester) async {
    api
      ..addInvestment('i1', 'c1', 3000, today, unpaid: 0)
      ..addInvestment('i2', 'c2', 1000, today)
      ..addInvestment('old', 'c1', 999, '${year - 1}-05-01');
    await api.run(() async {
      await api.open(tester, MainDashboardScreen(onToggleTheme: () {}));
      await tap(tester, find.widgetWithText(Tab, 'Investments'));
      expect(find.text('₹4,000'), findsNWidgets(2)); // card and total
      expect(find.text('₹3,000 · 75%'), findsOneWidget);
      expect(find.text('₹1,000 unpaid'), findsOneWidget);
      expect(find.text('₹999'), findsNothing);
      expect(find.text('Investment'), findsOneWidget); // chart

      await tap(tester, find.byIcon(Icons.arrow_drop_down));
      await tap(tester, find.text(financialYearLabel(year - 1)).last);
    });
    expect(find.text('₹999'), findsWidgets);
  });

  testWidgets('one worker, then everyone, can be marked as paid',
      (tester) async {
    api
      ..addInvestment('i1', 'c1', 800, today, description: 'Weeding')
      ..addWorker('w1', 'i1', 'Ravi', 500)
      ..addWorker('w2', 'i1', 'Sita', 300);
    await api.run(() async {
      await api.open(tester, const InvestmentsScreen());
      await tap(tester, find.text('Weeding'));
      expect(find.text('Workers (2)'), findsOneWidget);
      await tap(tester, find.text('Ravi'));
      expect(find.text('₹300 unpaid'), findsOneWidget);
      await tap(tester, find.text('Mark as paid'));
      expect(find.text('Weeding · ₹300 · Paid'), findsOneWidget);
      expect(find.text('Mark as unpaid'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
    });
    expect(api.sent('PATCH').map((r) => '${r.url.path}?${r.url.query}'), [
      '/api/workers/w1/payment?paymentDone=true',
      '/api/investments/i1/payment?paymentDone=true',
    ]);
    expect(find.byType(InvestmentDetailScreen), findsNothing);
    expect(find.textContaining('unpaid'), findsNothing);
  });

  testWidgets('a failed payment changes nothing and shows why', (tester) async {
    api.addInvestment('i1', 'c1', 800, today);
    api.failures['/investments/i1/payment'] = (403, 'ACCESS_DENIED');
    await api.run(() async {
      await api.open(tester, const InvestmentsScreen());
      await tap(tester, find.text('Seeds'));
      await tap(tester, find.text('Mark as paid'));
    });
    expect(find.text('You do not have access to this'), findsOneWidget);
    expect(find.text('Mark as paid'), findsOneWidget);
  });

  testWidgets('an investment is removed after confirming', (tester) async {
    api.addInvestment('i1', 'c1', 800, today);
    await api.run(() async {
      await api.open(tester, const InvestmentsScreen());
      await tap(tester, find.text('Seeds'));
      await tap(tester, find.byTooltip('Remove investment'));
      await tap(tester, find.text('Remove'));
    });
    expect(api.sent('DELETE').single.url.path, '/api/investments/i1');
    expect(find.text('Nothing recorded for ${financialYearLabel(year)}.'),
        findsOneWidget);
  });

  testWidgets('screens fit a small phone', (tester) async {
    const size = Size(320, 568);
    api
      ..addInvestment('i1', 'c1', 12345678, today,
          description: 'Tractor hire for ploughing and levelling')
      ..addInvestment('i2', 'c2', 98765432.55, today);
    await api.run(() async {
      await api.open(tester, const InvestmentsScreen(), size: size);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Add investment'));
      await tap(tester, find.text('Workers'));
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
    });
    expect(tester.takeException(), isNull);
  });
}
