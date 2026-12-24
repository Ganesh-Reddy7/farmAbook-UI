import 'package:farmabook/core/l10n/app_language.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/network/api_exception.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/features/market/data/invoice_pdf.dart';
import 'package:farmabook/features/market/models/listing.dart';
import 'package:farmabook/features/market/models/market_enums.dart';
import 'package:farmabook/features/market/models/market_notice.dart';
import 'package:farmabook/features/market/models/market_order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_market_api.dart';

void main() {
  tearDown(() => useLanguage(AppLanguage.english));

  test('enums are written the way the backend does', () {
    expect(OrderStatus.pickupScheduled.json, 'PICKUP_SCHEDULED');
    expect(enumFromJson(QualityGrade.values, 'A'), QualityGrade.a);
    expect(enumFromJson(OrderStatus.values, 'FROM_THE_FUTURE'), isNull);
  });

  test('reads an order of two farmers', () {
    final order =
        OrderDetail.fromJson(FakeMarketApi.fixture('order_completed'));
    expect(order.buying, isTrue);
    expect(order.items, hasLength(2));
    expect(order.items.map((i) => i.amount).reduce((a, b) => a + b),
        order.order.amount);
    expect(order.items.where((i) => i.rating?.stars == 5), hasLength(1));
    expect(order.shipment!.vehicleNumber, 'TS03AB1234');
    expect(order.items.first.sellerPhone, isNotNull);
  });

  test('a farmer gets the own part and no contacts before the payment', () {
    final order =
        OrderDetail.fromJson(FakeMarketApi.fixture('order_to_confirm'));
    expect(order.selling, isTrue);
    expect(order.items, hasLength(1));
    expect(order.buyerPhone, isNull);
    expect(order.deliveryAddress, isNull);
    expect(order.payTo, isNull);
  });

  test('crop names follow the language', () {
    final row = FakeMarketApi.fixture('availability')[0];
    expect(CropAvailability.fromJson(row).cropName, 'Rice');
    useLanguage(AppLanguage.telugu);
    expect(CropAvailability.fromJson(row).cropName, isNot('Rice'));
  });

  test('every kind of notification has a sentence in every language', () {
    for (final language in AppLanguage.values) {
      useLanguage(language);
      final seen = <String>{};
      for (final type in NoticeType.values) {
        final text = MarketNotice(
                type: type,
                crop: 'Rice',
                person: 'Ravi',
                amount: 5,
                read: false,
                createdAt: DateTime(2026))
            .text(appTexts);
        expect(text, isNotEmpty);
        expect(seen.add(text), isTrue, reason: '$type repeats "$text"');
      }
    }
  });

  test('refusals are shown in the chosen language', () {
    useLanguage(AppLanguage.hindi);
    const refusals = [
      'The order has already moved on. Please refresh',
      'A price has changed. Please check the order again',
      'This transaction number was already used',
      'Please get your account verified before buying',
    ];
    for (final message in refusals) {
      expect(apiErrorText(ApiException(message)), isNot(message));
    }
  });

  testWidgets('makes an invoice', (tester) async {
    final order =
        OrderDetail.fromJson(FakeMarketApi.fixture('order_completed'));
    final pdf = await tester.runAsync(() => buildInvoicePdf(order));
    expect(String.fromCharCodes(pdf!.take(4)), '%PDF');
  });
}
