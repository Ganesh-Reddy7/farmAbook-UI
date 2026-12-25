import 'package:farmabook/core/network/json_enum.dart';

/// What others see of a seller or buyer.
class MarketPerson {
  const MarketPerson({
    required this.id,
    required this.name,
    this.verified = false,
    this.rating,
    this.ratingCount = 0,
  });

  final String id;
  final String name;
  final bool verified;

  /// Average stars, or null without ratings.
  final double? rating;
  final int ratingCount;

  factory MarketPerson.fromJson(Map<String, dynamic> json) => MarketPerson(
        id: json['id'],
        name: json['name'] ?? '',
        verified: json['verified'] ?? false,
        rating: numberFromJson(json['rating']),
        ratingCount: json['ratingCount'] ?? 0,
      );
}

class MarketRating {
  const MarketRating(
      {required this.stars, this.comment, required this.buyerName, this.createdAt});

  final int stars;
  final String? comment;
  final String buyerName;
  final DateTime? createdAt;

  factory MarketRating.fromJson(Map<String, dynamic> json) => MarketRating(
        stars: json['stars'],
        comment: json['comment'],
        buyerName: json['buyerName'] ?? '',
        createdAt: dateFromJson(json['createdAt']),
      );
}
