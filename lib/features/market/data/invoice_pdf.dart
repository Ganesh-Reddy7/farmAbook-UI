import 'dart:math';
import 'dart:typed_data';

import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/pdf/page_pdf.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';

const _itemsPerPage = 12;

/// The invoice of a paid order. A farmer gets one for the own part.
Future<Uint8List> buildInvoicePdf(OrderDetail detail) {
  final items = detail.items.where((item) => item.status.isLive).toList();
  final pages = max(1, (items.length / _itemsPerPage).ceil());
  return buildPagePdf('$appName invoice ${detail.order.number}', [
    for (var i = 0; i < pages; i++)
      (page) => _draw(
          page,
          detail,
          items.skip(i * _itemsPerPage).take(_itemsPerPage),
          first: i == 0,
          last: i == pages - 1),
  ]);
}

void _draw(PdfPageWriter page, OrderDetail detail, Iterable<OrderItem> items,
    {required bool first, required bool last}) {
  final t = appTexts;
  final order = detail.order;
  void text(String value, {bool bold = false}) => page.y +=
      page.write(value, bold: bold, color: bold ? pdfDark : pdfGrey) + 4;

  page.write(appName, size: 22, bold: true, color: pdfGreen);
  page.y +=
      page.write(t.marketInvoiceTitle, size: 22, bold: true, toRight: true) + 4;
  page.write(t.marketOrderNumber('${order.number}'), color: pdfGrey);
  page.y +=
      page.write(formatDate(order.createdAt), color: pdfGrey, toRight: true) +
          10;
  if (first) {
    text(t.marketBuyer);
    text(order.buyer.name, bold: true);
    if (detail.deliveryAddress != null) text(detail.deliveryAddress!);
  }

  page.heading(order.cropName);
  for (final item in items) {
    page.row(item.seller.name, item.amount);
    text('   ${t.marketOfferFor(formatNumber(item.quantity), formatMoney(item.price))}'
        ' · ${item.grade.short(t)}');
    text('   ${item.place}');
    page.y += 6;
  }
  if (!last) return;
  page.line();
  page.row(t.total, order.amount, bold: true, color: pdfGreen);
  final refund = detail.dispute?.refund;
  if (refund != null && refund > 0 && detail.buying) {
    text(t.marketRefundValue(formatMoney(refund)));
  }
  final payment = detail.payment;
  if (payment != null && payment.status != PaymentStatus.rejected) {
    text('${t.marketReference}: ${payment.reference}');
  }
}
