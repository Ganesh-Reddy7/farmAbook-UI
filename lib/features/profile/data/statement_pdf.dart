import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/pdf/page_pdf.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/profit_report.dart';

import '../models/year_statement.dart';

/// The statement of a year on one page.
Future<Uint8List> buildStatementPdf(
  YearStatement statement, {
  required String name,
  required String phone,
  required List<CropProfit> crops,
  required DateTime today,
}) =>
    buildPagePdf('$appName statement ${financialYearLabel(statement.year)}',
        [(page) => _draw(page, statement, name, phone, crops, today)]);

void _draw(PdfPageWriter page, YearStatement s, String name, String phone,
    List<CropProfit> crops, DateTime today) {
  void row(String label, double amount, {bool bold = false, Color? color}) =>
      page.row(label, amount.round(), bold: bold, color: color);
  Color result(double amount) => amount < 0 ? pdfRed : pdfGreen;

  page.write(appName, size: 22, bold: true, color: pdfGreen);
  page.y += page.write(financialYearLabel(s.year),
          size: 22, bold: true, toRight: true) +
      4;
  page.write(appTexts.statementPeriod, color: pdfGrey);
  page.y += page.write(appTexts.madeOn(formatDate(today)),
          color: pdfGrey, toRight: true) +
      14;
  page.y += page.write(name, size: 14, bold: true) + 2;
  page.y += page.write(phone, color: pdfGrey) + 4;

  page.heading(appTexts.summary);
  row(appTexts.income, s.income);
  row(appTexts.spending, s.spending);
  row(s.profit < 0 ? appTexts.loss : appTexts.profit, s.profit.abs(),
      bold: true, color: result(s.profit));

  page.heading(appTexts.crops);
  row(appTexts.returns, s.cropReturns);
  row(appTexts.investment, s.cropInvestment);
  row(appTexts.profit, s.cropProfit, bold: true, color: result(s.cropProfit));
  // The backend sends the best and the lowest few, which fit on the page
  for (final crop in crops.take(10)) {
    row('   ${crop.cropName}', crop.profit);
  }

  page.heading(appTexts.tabTractor);
  row(appTexts.returns, s.tractor.totalReturns);
  row(appTexts.expenses, s.tractor.totalExpenses);
  row(appTexts.profit, s.tractorProfit,
      bold: true, color: result(s.tractorProfit));

  page.heading(appTexts.openLoansOn(formatDate(today)));
  row(appTexts.youLent, s.lent);
  row(appTexts.youOwe, s.owed);
}
