import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

import 'listing.dart';
import 'market_enums.dart';
import 'market_person.dart';

/// An order in a list. For a seller, quantity and amount are the own part.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.number,
    required this.cropName,
    required this.quantity,
    required this.amount,
    required this.farmers,
    required this.buyer,
    required this.status,
    this.itemStatus,
    this.dueAt,
    required this.createdAt,
  });

  final String id;
  final int number;
  final String cropName;
  final double quantity;
  final double amount;
  final int farmers;
  final MarketPerson buyer;
  final OrderStatus status;
  final OrderItemStatus? itemStatus;

  /// When the current step runs out.
  final DateTime? dueAt;
  final DateTime createdAt;

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
        id: json['id'],
        number: json['orderNumber'],
        cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
        quantity: numberFromJson(json['quantity'])!,
        amount: numberFromJson(json['amount'])!,
        farmers: json['farmers'],
        buyer: MarketPerson.fromJson(json['buyer']),
        status: enumFromJson(OrderStatus.values, json['status'])!,
        itemStatus: enumFromJson(OrderItemStatus.values, json['itemStatus']),
        dueAt: dateFromJson(json['dueAt']),
        createdAt: dateFromJson(json['createdAt'])!,
      );
}

/// The part of an order one farmer delivers.
class OrderItem {
  const OrderItem({
    required this.id,
    required this.listingId,
    required this.seller,
    this.sellerPhone,
    this.variety,
    required this.grade,
    required this.place,
    required this.quantity,
    required this.price,
    required this.amount,
    required this.status,
    this.rating,
  });

  final String id;
  final String listingId;
  final MarketPerson seller;
  final String? sellerPhone;
  final String? variety;
  final QualityGrade grade;
  final String place;
  final double quantity;
  final double price;
  final double amount;
  final OrderItemStatus status;
  final MarketRating? rating;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'],
        listingId: json['listingId'],
        seller: MarketPerson.fromJson(json['seller']),
        sellerPhone: json['sellerPhone'],
        variety: json['variety'],
        grade: enumFromJson(QualityGrade.values, json['grade']) ??
            QualityGrade.c,
        place: '${json['villageName'] ?? ''}, ${json['districtName'] ?? ''}',
        quantity: numberFromJson(json['quantity'])!,
        price: numberFromJson(json['price'])!,
        amount: numberFromJson(json['amount'])!,
        status: enumFromJson(OrderItemStatus.values, json['status'])!,
        rating: json['rating'] == null
            ? null
            : MarketRating.fromJson(json['rating']),
      );
}

/// Where the buyer sends the money.
class PaymentInstructions {
  const PaymentInstructions(
      {this.upiId, required this.payeeName, required this.amount});

  /// Null while the server has none set up.
  final String? upiId;
  final String payeeName;
  final double amount;

  factory PaymentInstructions.fromJson(Map<String, dynamic> json) =>
      PaymentInstructions(
        upiId: json['upiId'],
        payeeName: json['payeeName'] ?? '',
        amount: numberFromJson(json['amount'])!,
      );
}

class MarketPayment {
  const MarketPayment({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.buyerName,
    required this.amount,
    required this.reference,
    required this.status,
    this.note,
    this.submittedAt,
  });

  final String id;
  final String orderId;
  final int orderNumber;
  final String buyerName;
  final double amount;
  final String reference;
  final PaymentStatus status;
  final String? note;
  final DateTime? submittedAt;

  factory MarketPayment.fromJson(Map<String, dynamic> json) => MarketPayment(
        id: json['id'],
        orderId: json['orderId'],
        orderNumber: json['orderNumber'],
        buyerName: json['buyerName'] ?? '',
        amount: numberFromJson(json['amount'])!,
        reference: json['reference'],
        status: enumFromJson(PaymentStatus.values, json['status'])!,
        note: json['note'],
        submittedAt: dateFromJson(json['submittedAt']),
      );
}

class MarketPayout {
  const MarketPayout({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.payeeName,
    this.upiId,
    required this.kind,
    required this.amount,
    required this.paid,
    this.reference,
  });

  final String id;
  final String orderId;
  final int orderNumber;
  final String payeeName;
  final String? upiId;
  final PayoutKind kind;
  final double amount;
  final bool paid;
  final String? reference;

  factory MarketPayout.fromJson(Map<String, dynamic> json) => MarketPayout(
        id: json['id'],
        orderId: json['orderId'],
        orderNumber: json['orderNumber'],
        payeeName: json['payeeName'] ?? '',
        upiId: json['upiId'],
        kind: enumFromJson(PayoutKind.values, json['kind'])!,
        amount: numberFromJson(json['amount'])!,
        paid: json['status'] == 'PAID',
        reference: json['reference'],
      );
}

class Shipment {
  const Shipment({
    required this.pickupDate,
    required this.vehicleNumber,
    required this.driverName,
    required this.driverPhone,
  });

  final DateTime pickupDate;
  final String vehicleNumber;
  final String driverName;
  final String driverPhone;

  factory Shipment.fromJson(Map<String, dynamic> json) => Shipment(
        pickupDate: dateFromJson(json['pickupDate'])!,
        vehicleNumber: json['vehicleNumber'],
        driverName: json['driverName'],
        driverPhone: json['driverPhone'],
      );

  Map<String, dynamic> toJson() => {
        'pickupDate': pickupDate.toIso8601String().substring(0, 10),
        'vehicleNumber': vehicleNumber,
        'driverName': driverName,
        'driverPhone': driverPhone,
      };
}

class Dispute {
  const Dispute({
    required this.orderId,
    required this.openedBy,
    required this.reason,
    required this.description,
    this.image,
    required this.resolved,
    this.resolution,
    this.refund,
  });

  final String orderId;
  final String openedBy;
  final DisputeReason reason;
  final String description;

  /// Base64.
  final String? image;
  final bool resolved;
  final String? resolution;
  final double? refund;

  factory Dispute.fromJson(Map<String, dynamic> json) => Dispute(
        orderId: json['orderId'],
        openedBy: json['openedBy'] ?? '',
        reason: enumFromJson(DisputeReason.values, json['reason']) ??
            DisputeReason.other,
        description: json['description'] ?? '',
        image: json['image'],
        resolved: json['status'] == 'RESOLVED',
        resolution: json['resolution'],
        refund: numberFromJson(json['refundAmount']),
      );
}

/// What the user may see of an order. A seller gets the own items only.
class OrderDetail {
  const OrderDetail({
    required this.order,
    this.side,
    this.deliveryAddress,
    this.buyerPhone,
    required this.items,
    this.payTo,
    this.payment,
    this.shipment,
    this.dispute,
    this.payouts = const [],
  });

  final OrderSummary order;

  /// Null for an admin.
  final TradeSide? side;
  final String? deliveryAddress;
  final String? buyerPhone;
  final List<OrderItem> items;
  final PaymentInstructions? payTo;
  final MarketPayment? payment;
  final Shipment? shipment;
  final Dispute? dispute;
  final List<MarketPayout> payouts;

  bool get buying => side == TradeSide.buying;
  bool get selling => side == TradeSide.selling;

  Iterable<OrderItem> itemsWith(OrderItemStatus status) =>
      items.where((item) => item.status == status);

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    T? part<T>(String key, T Function(Map<String, dynamic>) read) =>
        json[key] == null ? null : read(json[key]);
    return OrderDetail(
      order: OrderSummary.fromJson(json['order']),
      side: enumFromJson(TradeSide.values, json['side']),
      deliveryAddress: json['deliveryAddress'],
      buyerPhone: json['buyerPhone'],
      items: [for (final e in json['items'] as List) OrderItem.fromJson(e)],
      payTo: part('payTo', PaymentInstructions.fromJson),
      payment: part('payment', MarketPayment.fromJson),
      shipment: part('shipment', Shipment.fromJson),
      dispute: part('dispute', Dispute.fromJson),
      payouts: [
        for (final e in json['payouts'] as List? ?? [])
          MarketPayout.fromJson(e)
      ],
    );
  }
}

/// Who could deliver a large quantity, cheapest first.
class Quote {
  const Quote({
    required this.lines,
    required this.quantity,
    required this.missing,
    required this.total,
    this.average,
    required this.suggestion,
  });

  final List<QuoteLine> lines;
  final double quantity;
  final double missing;
  final double total;
  final double? average;
  final PriceSuggestion suggestion;

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        lines: [for (final e in json['lines'] as List) QuoteLine.fromJson(e)],
        quantity: numberFromJson(json['quantity'])!,
        missing: numberFromJson(json['missingQuantity'])!,
        total: numberFromJson(json['total'])!,
        average: numberFromJson(json['averagePrice']),
        suggestion: PriceSuggestion.fromJson(json['priceSuggestion']),
      );
}

class QuoteLine {
  const QuoteLine(
      {required this.listing, required this.quantity, required this.amount});

  final Listing listing;
  final double quantity;
  final double amount;

  factory QuoteLine.fromJson(Map<String, dynamic> json) => QuoteLine(
        listing: Listing.fromJson(json['listing']),
        quantity: numberFromJson(json['quantity'])!,
        amount: numberFromJson(json['amount'])!,
      );
}
