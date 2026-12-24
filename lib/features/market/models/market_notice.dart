import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

enum NoticeType {
  verified,
  verificationRejected,
  inspectionDone,
  offerReceived,
  offerCountered,
  offerAccepted,
  offerRejected,
  sampleRequested,
  sampleSent,
  sampleDeclined,
  orderReceived,
  orderItemDeclined,
  orderReadyToPay,
  orderCancelled,
  paymentConfirmed,
  paymentRejected,
  pickupScheduled,
  orderDispatched,
  orderDelivered,
  disputeOpened,
  disputeResolved,
  payoutSent,
  ratingReceived,
}

/// Something that happened. The app writes the sentence, so it is in the
/// language chosen now.
class MarketNotice {
  const MarketNotice({
    required this.type,
    this.orderId,
    this.listingId,
    this.crop = '',
    this.person = '',
    this.amount = 0,
    required this.read,
    required this.createdAt,
  });

  /// Null for a type from a newer backend.
  final NoticeType? type;
  final String? orderId;
  final String? listingId;
  final String crop;
  final String person;
  final double amount;
  final bool read;
  final DateTime createdAt;

  factory MarketNotice.fromJson(Map<String, dynamic> json) => MarketNotice(
        type: enumFromJson(NoticeType.values, json['type']),
        orderId: json['orderId'],
        listingId: json['listingId'],
        crop: json['cropName'] == null
            ? ''
            : cropNameFrom(json['cropName'], json['cropDisplayName']),
        person: json['person'] ?? '',
        amount: numberFromJson(json['amount']) ?? 0,
        read: json['read'] ?? false,
        createdAt: dateFromJson(json['createdAt'])!,
      );

  String text(AppTexts t) {
    final money = formatMoney(amount);
    return switch (type) {
      NoticeType.verified => t.noticeVerified,
      NoticeType.verificationRejected => t.noticeVerificationRejected,
      NoticeType.inspectionDone => t.noticeInspectionDone(crop),
      NoticeType.offerReceived => t.noticeOfferReceived(person, money, crop),
      NoticeType.offerCountered => t.noticeOfferCountered(person, money, crop),
      NoticeType.offerAccepted => t.noticeOfferAccepted(person, crop, money),
      NoticeType.offerRejected => t.noticeOfferRejected(person, crop),
      NoticeType.sampleRequested => t.noticeSampleRequested(person, crop),
      NoticeType.sampleSent => t.noticeSampleSent(person, crop),
      NoticeType.sampleDeclined => t.noticeSampleDeclined(person, crop),
      NoticeType.orderReceived => t.noticeOrderReceived(person, crop, money),
      NoticeType.orderItemDeclined => t.noticeItemDeclined(person, crop),
      NoticeType.orderReadyToPay => t.noticeReadyToPay(crop, money),
      NoticeType.orderCancelled => t.noticeOrderCancelled(crop),
      NoticeType.paymentConfirmed => t.noticePaymentConfirmed(crop, money),
      NoticeType.paymentRejected => t.noticePaymentRejected(crop),
      NoticeType.pickupScheduled => t.noticePickupScheduled(person, crop),
      NoticeType.orderDispatched => t.noticeDispatched(crop),
      NoticeType.orderDelivered => t.noticeDelivered(person, crop, money),
      NoticeType.disputeOpened => t.noticeDisputeOpened(person, crop),
      NoticeType.disputeResolved => t.noticeDisputeResolved(crop, money),
      NoticeType.payoutSent => t.noticePayoutSent(money, crop),
      NoticeType.ratingReceived => t.noticeRated(person, crop),
      null => crop,
    };
  }
}
