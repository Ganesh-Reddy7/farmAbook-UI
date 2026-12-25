import 'package:farmabook/core/l10n/texts.dart';

enum BuyerType {
  trader,
  miller,
  processor,
  retailer,
  exporter,
  cooperative,
  consumer;

  String label(AppTexts texts) => switch (this) {
        trader => texts.buyerTrader,
        miller => texts.buyerMiller,
        processor => texts.buyerProcessor,
        retailer => texts.buyerRetailer,
        exporter => texts.buyerExporter,
        cooperative => texts.buyerCooperative,
        consumer => texts.buyerConsumer,
      };
}

enum VerificationStatus { notSubmitted, pending, verified, rejected }

enum VerificationDocument {
  aadhaar,
  pan,
  gst,
  tradeLicence,
  landRecord;

  String label(AppTexts texts) => switch (this) {
        aadhaar => texts.documentAadhaar,
        pan => texts.documentPan,
        gst => texts.documentGst,
        tradeLicence => texts.documentTradeLicence,
        landRecord => texts.documentLandRecord,
      };
}

enum QualityGrade {
  a,
  b,
  c;

  String label(AppTexts texts) => switch (this) {
        a => texts.gradeA,
        b => texts.gradeB,
        c => texts.gradeC,
      };

  String short(AppTexts texts) => texts.gradeShort(name.toUpperCase());
}

enum ListingStatus { active, paused, closed }

enum InspectionStatus { none, requested, passed, failed }

enum ListingFileKind { photo, certificate, inspectionReport }

enum ListingSort {
  newest,
  priceLow,
  priceHigh,
  rating;

  String label(AppTexts texts) => switch (this) {
        newest => texts.marketSortNewest,
        priceLow => texts.marketSortPriceLow,
        priceHigh => texts.marketSortPriceHigh,
        rating => texts.marketSortRating,
      };
}

enum OfferStatus {
  pending,
  countered,
  accepted,
  rejected,
  withdrawn,
  expired;

  bool get isOpen => this == pending || this == countered;

  String label(AppTexts texts) => switch (this) {
        pending => texts.offerPending,
        countered => texts.offerCountered,
        accepted => texts.offerAccepted,
        rejected => texts.offerRejected,
        withdrawn => texts.offerWithdrawn,
        expired => texts.offerExpired,
      };
}

enum SampleStatus {
  requested,
  sent,
  declined;

  String label(AppTexts texts) => switch (this) {
        requested => texts.sampleRequested,
        sent => texts.sampleSent,
        declined => texts.sampleDeclined,
      };
}

/// The first seven are the steps of an order, in this order.
enum OrderStatus {
  awaitingFarmers,
  awaitingPayment,
  paymentReview,
  paid,
  pickupScheduled,
  inTransit,
  completed,
  disputed,
  refunded,
  cancelled;

  /// Between payment and delivery a problem can be reported.
  bool get isUnderWay =>
      this == paid || this == pickupScheduled || this == inTransit;

  bool get isPaid => isUnderWay || this == completed;

  String label(AppTexts texts) => switch (this) {
        awaitingFarmers => texts.orderAwaitingFarmers,
        awaitingPayment => texts.orderAwaitingPayment,
        paymentReview => texts.orderPaymentReview,
        paid => texts.orderPaid,
        pickupScheduled => texts.orderPickupScheduled,
        inTransit => texts.orderInTransit,
        completed => texts.orderCompleted,
        disputed => texts.orderDisputed,
        refunded => texts.orderRefunded,
        cancelled => texts.orderCancelled,
      };
}

enum OrderItemStatus {
  pending,
  accepted,
  declined,
  handedOver,
  delivered,
  cancelled;

  bool get isLive => this != declined && this != cancelled;

  String label(AppTexts texts) => switch (this) {
        pending => texts.itemPending,
        accepted => texts.itemAccepted,
        declined => texts.itemDeclined,
        handedOver => texts.itemHandedOver,
        delivered => texts.itemDelivered,
        cancelled => texts.itemCancelled,
      };
}

enum PaymentStatus { submitted, held, rejected, released }

enum PayoutKind { farmer, refund }

enum DisputeReason {
  quality,
  quantity,
  notDelivered,
  damaged,
  other;

  String label(AppTexts texts) => switch (this) {
        quality => texts.problemQuality,
        quantity => texts.problemQuantity,
        notDelivered => texts.problemNotDelivered,
        damaged => texts.problemDamaged,
        other => texts.problemOther,
      };
}

enum TradeSide { buying, selling }

enum PriceBasis { mandi, sales, listings, msp }
