import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../utils/formatters.dart';

const _page = Size(595, 842); // A4 in points
const _sharpness = 3.0;
const pdfGreen = Color(0xFF2E7D32);
const pdfRed = Color(0xFFC62828);
const pdfDark = Color(0xFF1B1B1B);
const pdfGrey = Color(0xFF616161);

/// A4 pages, each drawn by one of [pages]. A page is a picture, because the pdf
/// package cannot join the letters of Telugu and Hindi names, and its own fonts
/// have no rupee sign.
Future<Uint8List> buildPagePdf(
    String title, List<void Function(PdfPageWriter)> pages) async {
  final document = pw.Document(title: title);
  for (final draw in pages) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_sharpness);
    canvas.drawRect(
        Offset.zero & _page, Paint()..color = const Color(0xFFFFFFFF));
    draw(PdfPageWriter._(canvas));
    final picture = recorder.endRecording();
    final image = await picture.toImage((_page.width * _sharpness).round(),
        (_page.height * _sharpness).round());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    final content = pw.MemoryImage(png!.buffer.asUint8List());
    document.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Image(content, fit: pw.BoxFit.fill),
    ));
  }
  return document.save();
}

/// Writes line by line from the top of a page.
class PdfPageWriter {
  PdfPageWriter._(this._canvas);

  final Canvas _canvas;
  static const _left = 48.0;
  final _right = _page.width - _left;

  /// Where the next line starts.
  double y = 48;

  /// Writes at [y] without moving on. Returns the height of the text.
  double write(String text,
      {double size = 12,
      Color color = pdfDark,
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
    painter.paint(_canvas, Offset(toRight ? _right - painter.width : _left, y));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  void line() {
    _canvas.drawLine(Offset(_left, y), Offset(_right, y),
        Paint()..color = const Color(0xFFDDDDDD));
    y += 10;
  }

  void row(String label, num amount, {bool bold = false, Color? color}) {
    write(label, bold: bold, color: bold ? pdfDark : pdfGrey);
    y += write(formatMoney(amount),
            bold: bold, color: color ?? pdfDark, toRight: true) +
        7;
  }

  void heading(String text) {
    y += 14;
    y += write(text, size: 14, bold: true, color: pdfGreen) + 6;
    line();
  }
}

typedef SharePdf = Future<void> Function(Uint8List pdf, String fileName);

/// Opens the phone's share sheet.
final sharePdfProvider = Provider<SharePdf>((_) => (pdf, fileName) async {
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(pdf, mimeType: 'application/pdf')],
        fileNameOverrides: [fileName],
      ));
    });
