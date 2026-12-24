import 'dart:convert';

import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/tractor/models/tractor_labels.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/screens/tractor_screen.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_tractor_api.dart';

void main() {
  late FakeTractorApi api;
  final today = DateTime.now();
  final year = financialYearOf(today);

  setUp(() {
    FakeTractorApi.signIn();
    api = FakeTractorApi()
      ..clients.add({
        'id': 1, 'name': 'Ramesh', 'phone': '098765 43210', //
        'clientType': 'NORMAL',
      })
      ..addActivity(1, 'Ramesh', 138000, 54000, today, clientId: 1)
      ..addExpense(1, 'Fuel', 3800, today, litres: 40, notes: 'Diesel');
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Scrolling to something already visible would also move the tab view
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String tab,
      {Size size = const Size(400, 2400),
      ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        themeMode: mode,
        darkTheme: ThemeData.dark(),
        home: const Scaffold(body: TractorScreen()),
      ),
    ));
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(Tab, tab));
  }

  CommonBarChart chart(WidgetTester tester, String legend) => tester
      .widgetList<CommonBarChart>(find.byType(CommonBarChart))
      .firstWhere((c) => c.legend1 == legend);

  testWidgets('cards and charts show the current April to March year',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Summary');
      expect(find.text('₹1,38,000'), findsOneWidget);
      expect(find.text('₹3,800'), findsOneWidget);
      // The cards open their tab
      await tap(tester, find.text('Total Expenses').first);
      expect(find.text('All-Time Expenses'), findsOneWidget);
      await tap(tester, find.widgetWithText(Tab, 'Summary'));
      final years = api.requests
          .where((r) => r.url.path.endsWith('yearly-stats'))
          .map((r) => r.url.queryParameters['endYear']);
      expect(years.toSet(), {'$year'});
      expect(chart(tester, 'Total Returns').labels.last, shortYearLabel(year));
    });
  });

  testWidgets('monthly returns are labelled the right way round',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      final monthly = chart(tester, 'Total Amount');
      expect(monthly.labels.first, 'Apr');
      expect(monthly.legend2, 'Amount Received');
      expect(monthly.values, contains(138000));
      expect(monthly.values2, contains(54000));
    });
  });

  testWidgets("a tractor's page asks for that tractor only", (tester) async {
    api.addActivity(2, 'Someone', 500, 0, today, tractorId: 8);
    await api.run(() async {
      await open(tester, 'Tractor');
      expect(chart(tester, 'Returns').values, contains(138500));
      await tap(tester, find.text('Mahindra 575 DI (TS09AB1234)'));
      expect(api.requests.last.url.queryParameters['tractorId'], '7');
      expect(chart(tester, 'Returns').values, contains(138000));
      expect(find.text('₹1,34,200'), findsOneWidget); // net profit
    });
  });

  testWidgets('closing a payment asks first and updates every total',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      await tap(tester, find.text('Ramesh'));
      expect(find.text('₹84,000'), findsOneWidget);
      await tap(tester, find.text('Close Payment'));
      await tap(tester, find.text('Cancel'));
      expect(api.sent('POST'), isEmpty);

      await tap(tester, find.text('Close Payment'));
      await tap(tester, find.text('Close payment'));
      expect(api.sent('POST').single.url.queryParameters['paymentAmount'],
          '84000.0');
      // Back on the list, which has reloaded
      expect(find.text('PAID'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget); // balance
    });
  });

  testWidgets('a payment cannot be more than the balance', (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      await tap(tester, find.text('Ramesh'));
      await tester.enterText(find.byType(TextField), '84001');
      expect(find.text('84001'), findsNothing);
      await tester.enterText(find.byType(TextField), '500.50');
      await tap(tester, find.text('Add Payment').last);
      expect(api.activities.single['amountPaid'], 54500.5);
    });
  });

  testWidgets('a new expense shows in the list and the top cards',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Expenses');
      expect(find.text('All-Time Expenses'), findsOneWidget);
      await tap(tester, find.byTooltip('Add expense'));
      await tap(tester, find.text('Select date'));
      await tap(tester, find.text('OK'));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(1), '10');
      await tester.enterText(fields.at(2), '1200');
      await tap(tester, find.textContaining('Save'));
      expect(find.text('₹1,200'), findsOneWidget);
      expect(find.text('₹5,000'), findsOneWidget); // card above the tabs
    });
  });

  testWidgets('filters use the financial year and the right calendar month',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      expect(find.text('Returns for ${financialYearLabel(year)}'),
          findsOneWidget);
      await tap(tester, find.byTooltip('Filter'));
      expect(find.text('Filter Returns'), findsOneWidget);
      await tap(tester, find.text('Monthly'));
      await tap(
          tester,
          find.text('${monthName(today.month)} ${today.year}').last);
      await tap(tester, find.text('Jan').last);
      await tap(tester, find.text('Apply Filter'));
      expect(find.text('Returns for January ${year + 1}'), findsOneWidget);
      expect(api.requests.last.url.queryParameters,
          {'year': '${year + 1}', 'month': '1'});
    });
  });

  testWidgets('status tabs and sorting work', (tester) async {
    api.addActivity(2, 'Suresh', 9000, 0, today);
    await api.run(() async {
      await open(tester, 'Returns', mode: ThemeMode.dark);
      await tap(tester, find.byTooltip('Sort'));
      // Readable on the light sheet
      final title = tester.widget<Text>(find.text('Sort By Amount'));
      expect(title.style!.color, isNot(Colors.white));
      await tap(tester, find.text('Low to High'));
      expect(tester.getTopLeft(find.text('Suresh')).dy,
          lessThan(tester.getTopLeft(find.text('Ramesh')).dy));
      await tap(tester, find.text('Pending'));
      expect(find.text('Ramesh'), findsNothing);
      expect(find.text('Suresh'), findsOneWidget);
    });
  });

  testWidgets('"Others" opens without a phone number', (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      await tap(tester, find.byTooltip('Clients'));
      expect(find.text('₹84,000 due • 4.5 acres'), findsOneWidget);
      await tap(tester, find.text('Others'));
      expect(find.byIcon(Icons.perm_phone_msg), findsNothing);
      expect(find.text('No Records found'), findsOneWidget);
    });
  });

  testWidgets('a client is saved without a date and appears in the list',
      (tester) async {
    await api.run(() async {
      await open(tester, 'Returns');
      await tap(tester, find.byTooltip('Clients'));
      await tap(tester, find.text('Add Client'));
      expect(find.text('Date'), findsNothing);
      await tester.enterText(find.byType(TextFormField).at(0), 'Mahesh');
      await tester.enterText(find.byType(TextFormField).at(1), '9876543211');
      await tap(tester, find.text('Save Client'));
      expect(find.text('Mahesh'), findsOneWidget);
    });
  });

  Future<void> fillReturn(WidgetTester tester, String client) async {
    await open(tester, 'Returns', mode: ThemeMode.dark);
    await tap(tester, find.byTooltip('Add return'));
    for (var i = 0; i < 2; i++) {
      await tap(tester, find.textContaining('Select ').hitTestable().last);
      await tap(tester, find.text('OK'));
    }
    await tap(tester, find.text('Select client'));
    // Readable on the light sheet
    expect(tester.widget<Text>(find.text('Select Client')).style!.color,
        isNot(Colors.white));
    await tap(tester, find.text(client));
  }

  Future<void> saveReturn(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    final count = tester.widgetList(fields).length;
    await tester.enterText(fields.at(count - 3), '2');
    await tester.enterText(fields.at(count - 2), '6000');
    await tap(tester, find.text('Save Return'));
  }

  testWidgets("a return for a saved client counts in the client's balance",
      (tester) async {
    await api.run(() async {
      await fillReturn(tester, 'Ramesh • 098765 43210');
      expect(find.text('Enter name'), findsNothing);
      await saveReturn(tester);
      final body = jsonDecode(api.sent('POST').single.body);
      expect(body['clientId'], 1);
      expect(body['clientName'], 'Ramesh');
      await tap(tester, find.byTooltip('Clients'));
      expect(find.text('₹90,000 due • 6.5 acres'), findsOneWidget);
    });
  });

  testWidgets('a return for someone else keeps the typed name',
      (tester) async {
    await api.run(() async {
      await fillReturn(tester, 'Others (type a name)');
      await saveReturn(tester);
      expect(api.sent('POST'), isEmpty); // the name is missing
      await tester.enterText(find.byType(TextFormField).first, 'Walk-in');
      await tap(tester, find.text('Save Return'));
      final body = jsonDecode(api.sent('POST').single.body);
      expect(body['clientId'], isNull);
      expect(body['clientName'], 'Walk-in');
      expect(find.text('Walk-in'), findsOneWidget);
    });
  });

  testWidgets('a failed load says so and can be retried', (tester) async {
    api.failure = 'Server is busy';
    await api.run(() async {
      await open(tester, 'Expenses');
      expect(find.text('Server is busy'), findsWidgets);
      expect(find.textContaining('No expenses found'), findsNothing);
      api.failure = null;
      await tap(tester, find.text('Try again').first);
      expect(find.text('Server is busy'), findsNothing);
      expect(find.text('${formatDate(today)} • 40 L'), findsOneWidget);
    });
  });

  testWidgets('the dashboard shows real figures and runs jobs',
      (tester) async {
    api
      ..addJob(5, 'Seeding', 'Ramesh', today.add(const Duration(hours: 1)))
      ..addJob(6, 'Levelling', 'Old', today, status: 'COMPLETED');
    await api.run(() async {
      await open(tester, 'Summary');
      await tap(tester, find.byTooltip('Tractor jobs'));
      expect(find.text('No active task'), findsOneWidget);
      expect(find.text('2.5 h'), findsOneWidget);
      expect(find.text('₹1,38,000 in the last 7 days • ₹55,200/hr'),
          findsOneWidget);
      expect(find.text('40 L today • ₹3,800'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Levelling'), findsNothing);

      await tap(tester, find.text('Start'));
      await tap(tester, find.text('Start job'));
      expect(api.jobs.first['status'], 'IN_PROGRESS');
      expect(find.text('No active task'), findsNothing);
      expect(find.text('No upcoming tasks'), findsOneWidget);
      expect(find.textContaining('00:00:0'), findsOneWidget);

      await tap(tester, find.text('End'));
      await tap(tester, find.text('End job'));
      expect(api.jobs.first['status'], 'COMPLETED');
      await tap(tester, find.text('Schedules'));
      expect(find.text('Ramesh • Finished'), findsOneWidget);
    });
  });

  testWidgets('a job for an unsaved client needs a name', (tester) async {
    await api.run(() async {
      await open(tester, 'Summary');
      await tap(tester, find.byTooltip('Tractor jobs'));
      await tap(tester, find.text('Add'));
      await tap(tester, find.text('Client'));
      await tap(tester, find.text('Others'));
      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(
          field('Type of work, such as ploughing'), 'Seeding');
      await tester.enterText(field('Area'), '2');
      await tester.enterText(field('Rate per acre (₹)'), '1200');
      await tap(tester, find.text('Save Job'));
      expect(find.text('Please fill this in'), findsOneWidget);
      await tester.enterText(field("Client's name"), 'Walk-in');
      await tap(tester, find.text('Save Job'));
      final body = jsonDecode(api.sent('POST').single.body);
      expect(body['clientDisplayName'], 'Walk-in');
      expect(body['tractorId'], 7);
      expect(body['ratePerAcre'], 1200);
      expect(find.text('Seeding'), findsOneWidget);
    });
  });

  testWidgets('large amounts and long names fit on a small phone',
      (tester) async {
    api
      ..addActivity(3, 'Venkata Subrahmanya Narasimha Reddy', 99999999, 50,
          today, clientId: 1)
      ..addExpense(3, 'Maintenance', 99999999, today, notes: 'Gear box ' * 9)
      ..addJob(5, 'Rotavator and levelling work', 'Venkata Subrahmanya Reddy',
          today, status: 'IN_PROGRESS', elapsed: 90);
    await api.run(() async {
      for (final tab in ['Expenses', 'Tractor', 'Returns', 'Summary']) {
        await tester.pumpWidget(const SizedBox());
        await open(tester, tab, size: const Size(375, 640));
      }
      await tap(tester, find.byTooltip('Tractor jobs'));
      await tap(tester, find.text('Schedules'));
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'Returns', size: const Size(375, 640));
      await tap(tester, find.byTooltip('Clients'));
      await tap(tester, find.text('Ramesh'));
      await tap(tester, find.byType(InkWell).last);
    });
    expect(tester.takeException(), isNull);
  });
}
