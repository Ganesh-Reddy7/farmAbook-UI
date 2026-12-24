import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/profit_report.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/year_statement.dart';

const _page = Size(595, 842); // A4 in points
const _sharpness = 3.0;
const _green = Color(0xFF2E7D32);
const _red = Color(0xFFC62828);
const _dark = Color(0xFF1B1B1B);
const _grey = Color(0xFF616161);

/// One A4 page. The page is a picture, because the pdf package cannot join the
/// letters of Telugu and Hindi names, and its own fonts have no rupee sign.
Future<Uint8List> buildStatementPdf(
  YearStatement statement, {
  required String name,
  required String phone,
  required List<CropProfit> crops,
  required DateTime today,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(_sharpness);
  _draw(canvas, statement, name, phone, crops, today);
  final picture = recorder.endRecording();
  final image = await picture.toImage((_page.width * _sharpness).round(),
      (_page.height * _sharpness).round());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();

  final document = pw.Document(
      title: 'FarmAbook statement ${financialYearLabel(statement.year)}');
  final page = pw.MemoryImage(png!.buffer.asUint8List());
  document.addPage(pw.Page(
    pageFormat: PdfPageFormat.a4,
    margin: pw.EdgeInsets.zero,
    build: (_) => pw.Image(page, fit: pw.BoxFit.fill),
  ));
  return document.save();
}

void _draw(Canvas canvas, YearStatement s, String name, String phone,
    List<CropProfit> crops, DateTime today) {
  const left = 48.0;
  final right = _page.width - left;
  var y = 48.0;
  canvas.drawRect(Offset.zero & _page, Paint()..color = const Color(0xFFFFFFFF));

  double write(String text, double at,
      {double size = 12,
      Color color = _dark,
      bool bold = false,
      bool toRight = false}) {
    final painter = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: size,
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: toRight ? 180 : 320);
    painter.paint(canvas, Offset(toRight ? right - painter.width : left, at));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  void line() {
    canvas.drawLine(Offset(left, y), Offset(right, y),
        Paint()..color = const Color(0xFFDDDDDD));
    y += 10;
  }

  void row(String label, double amount, {bool bold = false, Color? color}) {
    write(label, y, bold: bold, color: bold ? _dark : _grey);
    y += write(formatMoney(amount.round()), y,
            bold: bold, color: color ?? _dark, toRight: true) +
        7;
  }

  void heading(String text) {
    y += 14;
    y += write(text, y, size: 14, bold: true, color: _green) + 6;
    line();
  }

  Color result(double amount) => amount < 0 ? _red : _green;

  write('FarmAbook', y, size: 22, bold: true, color: _green);
  y += write(financialYearLabel(s.year), y,
          size: 22, bold: true, toRight: true) +
      4;
  write(appTexts.statementPeriod, y, color: _grey);
  y += write(appTexts.madeOn(formatDate(today)), y, color: _grey, toRight: true) +
      14;
  y += write(name, y, size: 14, bold: true) + 2;
  y += write(phone, y, color: _grey) + 4;

  heading(appTexts.summary);
  row(appTexts.income, s.income);
  row(appTexts.spending, s.spending);
  row(s.profit < 0 ? appTexts.loss : appTexts.profit, s.profit.abs(),
      bold: true, color: result(s.profit));

  heading(appTexts.crops);
  row(appTexts.returns, s.cropReturns);
  row(appTexts.investment, s.cropInvestment);
  row(appTexts.profit, s.cropProfit, bold: true, color: result(s.cropProfit));
  // The backend sends the best and the lowest few, which fit on the page
  for (final crop in crops.take(10)) {
    row('   ${crop.cropName}', crop.profit);
  }

  heading(appTexts.tabTractor);
  row(appTexts.returns, s.tractor.totalReturns);
  row(appTexts.expenses, s.tractor.totalExpenses);
  row(appTexts.profit, s.tractorProfit, bold: true, color: result(s.tractorProfit));

  heading(appTexts.openLoansOn(formatDate(today)));
  row(appTexts.youLent, s.lent);
  row(appTexts.youOwe, s.owed);
}

typedef SharePdf = Future<void> Function(Uint8List pdf, String fileName);

/// Opens the phone's share sheet.
final sharePdfProvider = Provider<SharePdf>((_) => (pdf, fileName) async {
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(pdf, mimeType: 'application/pdf')],
        fileNameOverrides: [fileName],
      ));
    });
