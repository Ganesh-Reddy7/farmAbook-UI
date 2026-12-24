import 'package:farmabook/core/network/json_enum.dart';

import 'listing.dart';
import 'market_enums.dart';
import 'market_person.dart';

/// A buyer's own price for part of a listing.
class Offer {
  const Offer({
    required this.id,
    required this.listing,
    required this.buyer,
    required this.quantity,
    required this.price,
    this.counterPrice,
    this.message,
    required this.status,
    required this.expiresAt,
  });

  final String id;
  final Listing listing;
  final MarketPerson buyer;
  final double quantity;
  final double price;

  /// The farmer's answer.
  final double? counterPrice;
  final String? message;
  final OfferStatus status;
  final DateTime expiresAt;

  double get total => quantity * (counterPrice ?? price);

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
        id: json['id'],
        listing: Listing.fromJson(json['listing']),
        buyer: MarketPerson.fromJson(json['buyer']),
        quantity: numberFromJson(json['quantity'])!,
        price: numberFromJson(json['price'])!,
        counterPrice: numberFromJson(json['counterPrice']),
        message: json['message'],
        status: enumFromJson(OfferStatus.values, json['status']) ??
            OfferStatus.expired,
        expiresAt: dateFromJson(json['expiresAt'])!,
      );
}

class SampleRequest {
  const SampleRequest({
    required this.id,
    required this.listing,
    required this.buyer,
    this.address,
    this.buyerPhone,
    required this.status,
  });

  final String id;
  final Listing listing;
  final MarketPerson buyer;

  /// Only for the farmer, while the sample has to be sent.
  final String? address;
  final String? buyerPhone;
  final SampleStatus status;

  factory SampleRequest.fromJson(Map<String, dynamic> json) => SampleRequest(
        id: json['id'],
        listing: Listing.fromJson(json['listing']),
        buyer: MarketPerson.fromJson(json['buyer']),
        address: json['address'],
        buyerPhone: json['buyerPhone'],
        status: enumFromJson(SampleStatus.values, json['status']) ??
            SampleStatus.declined,
      );
}
