import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

import 'listing.dart';
import 'market_enums.dart';

/// What waits for an admin, and how the market does.
class AdminOverview {
  const AdminOverview({
    required this.verifications,
    required this.payments,
    required this.payouts,
    required this.disputes,
    required this.inspections,
    required this.activeListings,
    required this.openOrders,
    required this.moneyHeld,
    required this.sales,
    required this.topCrops,
    required this.topRegions,
    required this.months,
  });

  final int verifications;
  final int payments;
  final int payouts;
  final int disputes;
  final int inspections;
  final int activeListings;
  final int openOrders;
  final double moneyHeld;
  final double sales;
  final List<({String crop, double quantity, double amount, double average})>
      topCrops;
  final List<({String place, int orders, double quantity})> topRegions;
  final List<({DateTime month, int orders, double amount})> months;

  factory AdminOverview.fromJson(Map<String, dynamic> json) => AdminOverview(
        verifications: json['verifications'],
        payments: json['payments'],
        payouts: json['payouts'],
        disputes: json['disputes'],
        inspections: json['inspections'],
        activeListings: json['activeListings'],
        openOrders: json['openOrders'],
        moneyHeld: numberFromJson(json['moneyHeld'])!,
        sales: numberFromJson(json['salesTotal'])!,
        topCrops: [
          for (final e in json['topCrops'] as List)
            (
              crop: cropNameFrom(e['cropName'], e['cropDisplayName']),
              quantity: numberFromJson(e['quantity'])!,
              amount: numberFromJson(e['amount'])!,
              average: numberFromJson(e['averagePrice'])!,
            )
        ],
        topRegions: [
          for (final e in json['topRegions'] as List)
            (
              place: '${e['districtName']}, ${e['stateName']}',
              orders: e['orders'] as int,
              quantity: numberFromJson(e['quantity'])!,
            )
        ],
        months: [
          for (final e in json['months'] as List)
            (
              month: dateFromJson(e['month'])!,
              orders: e['orders'] as int,
              amount: numberFromJson(e['amount'])!,
            )
        ],
      );
}

/// A person who wants to be verified.
class VerificationRequest {
  const VerificationRequest({
    required this.userId,
    required this.name,
    required this.phone,
    this.buyerType,
    this.address,
    required this.document,
    required this.image,
  });

  final String userId;
  final String name;
  final String phone;
  final BuyerType? buyerType;
  final String? address;
  final VerificationDocument? document;

  /// Base64.
  final String image;

  factory VerificationRequest.fromJson(Map<String, dynamic> json) =>
      VerificationRequest(
        userId: json['userId'],
        name: json['name'] ?? '',
        phone: json['phone'] ?? '',
        buyerType: enumFromJson(BuyerType.values, json['buyerType']),
        address: json['address'],
        document:
            enumFromJson(VerificationDocument.values, json['documentType']),
        image: json['image'],
      );
}

/// A crop to look at, with what the inspector needs to get there.
class InspectionRequest {
  const InspectionRequest(
      {required this.listing, required this.village, required this.farmerPhone});

  final Listing listing;
  final String village;
  final String farmerPhone;

  factory InspectionRequest.fromJson(Map<String, dynamic> json) =>
      InspectionRequest(
        listing: Listing.fromJson(json['listing']),
        village: json['villageName'] ?? '',
        farmerPhone: json['farmerPhone'] ?? '',
      );
}

/// A finished inspection, with the crop as it was that day.
class Inspection {
  const Inspection({
    required this.id,
    required this.listingId,
    required this.cropName,
    this.variety,
    required this.grade,
    required this.quantity,
    required this.place,
    required this.farmerName,
    required this.passed,
    required this.note,
    this.fileId,
    this.inspectorName,
    required this.date,
  });

  final String id;
  final String listingId;
  final String cropName;
  final String? variety;
  final QualityGrade grade;
  final double quantity;
  final String place;
  final String farmerName;
  final bool passed;
  final String note;
  final String? fileId;

  /// Null for inspections from before it was saved.
  final String? inspectorName;
  final DateTime date;

  String get title => variety == null ? cropName : '$cropName, $variety';

  factory Inspection.fromJson(Map<String, dynamic> json) => Inspection(
        id: json['id'],
        listingId: json['listingId'],
        cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
        variety: json['variety'],
        grade: enumFromJson(QualityGrade.values, json['grade']) ??
            QualityGrade.c,
        quantity: numberFromJson(json['quantity'])!,
        place: [json['villageName'], json['districtName'], json['stateName']]
            .join(', '),
        farmerName: json['farmerName'],
        passed: json['passed'],
        note: json['note'] ?? '',
        fileId: json['fileId'],
        inspectorName: json['inspectorName'],
        date: dateFromJson(json['inspectedAt'])!,
      );
}
