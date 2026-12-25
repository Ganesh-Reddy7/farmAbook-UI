import 'package:farmabook/core/network/json_enum.dart';

import 'market_enums.dart';
import 'region.dart';

class MarketProfile {
  const MarketProfile({
    required this.exists,
    required this.canSell,
    required this.displayName,
    this.buyerType,
    this.address,
    this.region = const Region(),
    this.upiId,
    this.status = VerificationStatus.notSubmitted,
    this.note,
    this.rating,
    this.ratingCount = 0,
  });

  /// False until it is saved the first time.
  final bool exists;
  final bool canSell;
  final String displayName;
  final BuyerType? buyerType;
  final String? address;
  final Region region;
  final String? upiId;
  final VerificationStatus status;

  /// Why the document was not accepted.
  final String? note;
  final double? rating;
  final int ratingCount;

  bool get verified => status == VerificationStatus.verified;

  factory MarketProfile.fromJson(Map<String, dynamic> json) => MarketProfile(
        exists: json['exists'] ?? false,
        canSell: json['canSell'] ?? false,
        displayName: json['displayName'] ?? '',
        buyerType: enumFromJson(BuyerType.values, json['buyerType']),
        address: json['address'],
        region: Region.fromJson(json),
        upiId: json['upiId'],
        status: enumFromJson(
                VerificationStatus.values, json['verificationStatus']) ??
            VerificationStatus.notSubmitted,
        note: json['verificationNote'],
        rating: numberFromJson(json['rating']),
        ratingCount: json['ratingCount'] ?? 0,
      );
}

/// What waits for the user, shown above the tabs.
class MarketSummary {
  const MarketSummary({
    required this.onSale,
    required this.offersToAnswer,
    required this.ordersToDo,
    required this.moneyComing,
    required this.unread,
  });

  final int onSale;
  final int offersToAnswer;
  final int ordersToDo;
  final double moneyComing;
  final int unread;

  factory MarketSummary.fromJson(Map<String, dynamic> json) => MarketSummary(
        onSale: json['onSale'],
        offersToAnswer: json['offersToAnswer'],
        ordersToDo: json['ordersToDo'],
        moneyComing: numberFromJson(json['moneyComing']) ?? 0,
        unread: json['unread'],
      );
}
