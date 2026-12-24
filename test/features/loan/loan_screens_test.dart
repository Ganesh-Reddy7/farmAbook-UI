import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/figure_cards.dart';
import 'package:farmabook/features/loan/models/lent_loan_dto.dart';
import 'package:farmabook/features/loan/screens/loan_management_screen.dart';
import 'package:farmabook/features/loan/widgets/loan_pie_card.dart';
import 'package:farmabook/features/loan/widgets/loan_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_farm_api.dart';

void main() {
  late FakeFarmApi api;

  setUp(() {
    FakeFarmApi.signIn();
    api = FakeFarmApi();
  });

  void addSampleLoans() => api
    ..addLoan(1, 'Suresh', 20000, lent: true, interest: 800.4)
    ..addLoan(2, 'Village bank', 50000,
        lent: false, interest: 1500, soon: true, matures: '2020-01-01', years: 1)
    ..addLoan(3, 'Mahesh', 7000, lent: true, interest: 9999, closed: true);

  Future<void> open(WidgetTester tester, {Size size = const Size(420, 2200)}) =>
      api.open(tester, const Material(child: LoanManagementScreen()),
          size: size);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String name) => find.widgetWithText(Tab, name);
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('totals come from the open loans only', (tester) async {
    addSampleLoans();
    await api.run(() async {
      await open(tester);
      Finder inCharts(String text) => find.descendant(
          of: find.byType(LoanPieCard), matching: find.text(text));
      Finder inCards(String text) => find.descendant(
          of: find.byType(FigureCards), matching: find.text(text));
      for (final amount in ['₹20,000', '₹50,000', '₹800', '₹1,500']) {
        expect(inCards(amount), findsOneWidget, reason: amount);
        expect(inCharts(amount), findsOneWidget, reason: amount);
      }
      expect(inCharts('2'), findsOneWidget); // open loans
      expect(inCharts('₹20,800'), findsOneWidget);
      expect(inCharts('₹51,500'), findsOneWidget);
      expect(find.textContaining('you would pay ₹30,700 more'), findsOneWidget);
      // Under debt and under near maturity
      expect(find.text('Matured 1 Jan 2020'), findsNWidgets(2));
      expect(find.text('Mahesh'), findsNothing);
      await tap(tester, find.text('See all').first);
      expect(find.text('Total lent'), findsOneWidget);
    });
  });

  testWidgets('lists filter, search and sort', (tester) async {
    addSampleLoans();
    api.addLoan(4, 'Anil', 90000, lent: true, started: '2025-01-01');
    await api.run(() async {
      await open(tester);
      await tap(tester, tab('Lent'));
      expect(find.text('Active (2)'), findsOneWidget);
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Suresh'), lessThan(top('Anil')));
      await tap(tester, find.byTooltip('Sort by: Newest first'));
      await tap(tester, find.text('Highest amount'));
      expect(top('Anil'), lessThan(top('Suresh')));

      await tester.enterText(find.byType(TextField), 'sur');
      await tester.pumpAndSettle();
      expect(find.text('Suresh'), findsOneWidget);
      expect(find.text('Anil'), findsNothing);
      await tap(tester, find.byTooltip('Clear'));

      await tap(tester, find.text('Closed (1)'));
      expect(find.text('Mahesh'), findsOneWidget);
      expect(find.text('Closed 30 Jun 2026'), findsOneWidget);
      expect(find.text('Suresh'), findsNothing);

      await tap(tester, tab('Maturity'));
      expect(find.text('Village bank'), findsOneWidget);
      await tap(tester, find.text('Lent (0)'));
      expect(find.text('No loans here.'), findsOneWidget);
    });
  });

  testWidgets('a new loan is checked, saved and listed', (tester) async {
    await api.run(() async {
      await open(tester);
      expect(find.textContaining('No open loans'), findsOneWidget);
      await tap(tester, tab('Debt'));
      await tap(tester, find.text('Add debt'));
      await tap(tester, find.text('Save loan'));
      expect(find.text('Enter the name'), findsOneWidget);
      expect(find.text('Enter a valid amount'), findsOneWidget);
      expect(find.text('Enter a rate from 0 to 100'), findsOneWidget);
      expect(api.sent('POST'), isEmpty);

      await tester.enterText(field('Borrowed from'), ' Ravi ');
      await tester.enterText(field('Amount (₹)'), '15000');
      await tester.enterText(field('Interest (% per month)'), '1.5');
      await tester.enterText(
          field('Maturity period in years (optional)'), '1.5');
      await tap(tester, find.text('Save loan'));
      expect(find.text('Enter whole years, from 1 to 50'), findsOneWidget);
      await tester.enterText(field('Maturity period in years (optional)'), '2');
      await tap(tester, find.text('Save loan'));

      expect(api.bodyOf('POST'), {
        'farmerId': 42,
        'source': 'Ravi',
        'principal': 15000.0,
        'interestRate': 1.5,
        'startDate': apiDate(DateTime.now()),
        'maturityPeriodYears': 2,
        'description': '',
        'isGiven': false,
      });
      expect(find.text('Loan saved'), findsOneWidget);
      expect(find.text('Ravi'), findsOneWidget);
    });
  });

  testWidgets('a payment updates the open loan and the totals',
      (tester) async {
    addSampleLoans();
    await api.run(() async {
      await open(tester);
      await tap(tester, tab('Lent'));
      await tap(tester, find.text('Suresh'));
      expect(find.text('₹20,800'), findsOneWidget);
      expect(find.text('No payments yet.'), findsOneWidget);
      // The panel follows the chosen amount; the same amounts are listed below
      expect(find.text('₹800'), findsOneWidget);
      await tap(tester, find.text('RETURNS'));
      expect(find.text('₹800'), findsNWidgets(2));
      await tap(tester, find.text('TOTAL'));
      expect(find.text('₹20,800'), findsNWidgets(2));
      await tap(tester, find.text('ACTUAL'));

      await tap(tester, find.text('Add payment'));
      await tester.enterText(field('Amount (₹)'), '20802');
      await tap(tester, find.text('Save payment'));
      expect(find.text('Only ₹20,801 is due'), findsOneWidget);

      await tester.enterText(field('Amount (₹)'), '5800.40');
      await tap(tester, find.text('Save payment'));
      expect(find.text('Payment saved'), findsOneWidget);
      expect(find.text('₹15,000'), findsNWidgets(2)); // principal left, total
      expect(find.text('Principal ₹5,000 | Interest ₹800'), findsOneWidget);

      await tap(tester, find.text('Add payment'));
      await tap(tester, find.text('Full amount, ₹15,000'));
      await tap(tester, find.text('Save payment'));
      expect(find.textContaining('paid back and closed'), findsOneWidget);
      expect(find.text('Add payment'), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Active (0)'), findsOneWidget);
      expect(find.text('Closed (2)'), findsOneWidget);
    });
  });

  testWidgets('a failed payment keeps the form and says why', (tester) async {
    addSampleLoans();
    api.failures['/loans/payment'] = (400, 'Try later');
    await api.run(() async {
      await open(tester);
      await tap(tester, tab('Lent'));
      await tap(tester, find.text('Suresh'));
      await tap(tester, find.text('Add payment'));
      await tester.enterText(field('Amount (₹)'), '10');
      await tap(tester, find.text('Save payment'));
      expect(find.text('Try later'), findsOneWidget);
      expect(field('Amount (₹)'), findsOneWidget);
    });
  });

  testWidgets('closing a loan needs a confirmation', (tester) async {
    addSampleLoans();
    await api.run(() async {
      await open(tester);
      await tap(tester, tab('Lent'));
      await tap(tester, find.text('Suresh'));
      await tap(tester, find.text('Close loan'));
      expect(find.textContaining('₹20,800 is still due'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(api.sent('PUT'), isEmpty);

      await tap(tester, find.text('Close loan'));
      await tap(tester, find.text('Close loan').last);
      expect(api.sent('PUT').single.url.path, '/api/loans/1/close');
      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('Add payment'), findsNothing);
    });
  });

  testWidgets('a failure is shown and can be retried', (tester) async {
    addSampleLoans();
    api.failures['/loans/farmer/42'] = (400, 'No service');
    await api.run(() async {
      await open(tester);
      expect(find.text('No service'), findsOneWidget);
      expect(find.text('–'), findsNWidgets(4));
      api.failures.clear();
      await tap(tester, find.text('Try again'));
      expect(find.byType(LoanPieCard), findsNWidgets(3));
    });
  });

  testWidgets('screens fit a small phone', (tester) async {
    addSampleLoans();
    api.addLoan(5, 'Sri Venkateswara Rythu Seva Cooperative Society', 98765432,
        lent: false, interest: 12345678, soon: true, matures: '2020-01-01');
    await api.run(() async {
      await open(tester, size: const Size(320, 640));
      expect(tester.takeException(), isNull);
      for (final name in ['Lent', 'Maturity', 'Debt']) {
        await tap(tester, tab(name));
        expect(tester.takeException(), isNull, reason: name);
      }
      final loan = find.textContaining('Sri Venkateswara');
      await tester.dragUntilVisible(
          loan, find.byType(ListView), const Offset(0, -60));
      await tester.drag(find.byType(ListView), const Offset(0, -60));
      await tester.pumpAndSettle();
      await tap(tester, loan);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Add payment'));
      expect(tester.takeException(), isNull);
    });
  });

  test('maturity wording', () {
    String? text(int days, {bool soon = true}) => maturityText(LentLoanDTO(
        nextMaturityDate:
            apiDate(DateUtils.addDaysToDate(DateTime.now(), days)),
        nearMaturity: soon));
    expect([text(0), text(1), text(12)],
        ['Matures today', 'Matures tomorrow', 'Matures in 12 days']);
    expect(text(-1), startsWith('Matured '));
    expect(text(200, soon: false), startsWith('Matures '));
    expect(maturityText(LentLoanDTO()), isNull);
  });
}
