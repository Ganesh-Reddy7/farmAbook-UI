import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

import 'market_enums.dart';
import 'market_person.dart';

/// A crop on sale. Quantities are in quintals, prices in rupees per quintal.
class Listing {
  const Listing({
    required this.id,
    required this.cropId,
    required this.cropName,
    this.variety,
    required this.quantity,
    required this.minOrder,
    required this.price,
    required this.negotiable,
    required this.grade,
    required this.organic,
    required this.availableFrom,
    required this.districtName,
    required this.stateName,
    required this.status,
    required this.inspection,
    required this.seller,
    this.photoId,
  });

  final String id;
  final String cropId;
  final String cropName;
  final String? variety;

  /// Still for sale.
  final double quantity;
  final double minOrder;
  final double price;
  final bool negotiable;
  final QualityGrade grade;
  final bool organic;
  final DateTime availableFrom;
  final String districtName;
  final String stateName;
  final ListingStatus status;
  final InspectionStatus inspection;
  final MarketPerson seller;
  final String? photoId;

  String get title => variety == null ? cropName : '$cropName, $variety';
  bool get soldOut => quantity <= 0;
  bool get onSale => status == ListingStatus.active && !soldOut;

  factory Listing.fromJson(Map<String, dynamic> json) => Listing(
        id: json['id'],
        cropId: json['cropId'],
        cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
        variety: json['variety'],
        quantity: numberFromJson(json['quantity'])!,
        minOrder: numberFromJson(json['minOrderQuantity'])!,
        price: numberFromJson(json['price'])!,
        negotiable: json['negotiable'] ?? false,
        grade: enumFromJson(QualityGrade.values, json['grade']) ??
            QualityGrade.c,
        organic: json['organic'] ?? false,
        availableFrom: dateFromJson(json['availableFrom'])!,
        districtName: json['districtName'] ?? '',
        stateName: json['stateName'] ?? '',
        status: enumFromJson(ListingStatus.values, json['status']) ??
            ListingStatus.closed,
        inspection:
            enumFromJson(InspectionStatus.values, json['inspectionStatus']) ??
                InspectionStatus.none,
        seller: MarketPerson.fromJson(json['seller']),
        photoId: json['photoId'],
      );
}

class ListingFile {
  const ListingFile({required this.id, required this.kind});

  final String id;
  final ListingFileKind kind;

  factory ListingFile.fromJson(Map<String, dynamic> json) => ListingFile(
      id: json['id'],
      kind: enumFromJson(ListingFileKind.values, json['kind']) ??
          ListingFileKind.photo);
}

class ListingDetail {
  const ListingDetail({
    required this.listing,
    required this.own,
    this.moisture,
    this.harvestDate,
    this.description,
    required this.villageName,
    required this.stateId,
    required this.districtId,
    this.inspectionNote,
    this.files = const [],
    this.msp,
    this.ratings = const [],
  });

  final Listing listing;
  final bool own;
  final double? moisture;
  final DateTime? harvestDate;
  final String? description;
  final String villageName;
  final String stateId;
  final String districtId;
  final String? inspectionNote;
  final List<ListingFile> files;

  /// The government's support price, if the crop has one.
  final double? msp;
  final List<MarketRating> ratings;

  List<ListingFile> filesOf(ListingFileKind kind) =>
      files.where((file) => file.kind == kind).toList();

  factory ListingDetail.fromJson(Map<String, dynamic> json) => ListingDetail(
        listing: Listing.fromJson(json['listing']),
        own: json['own'] ?? false,
        moisture: numberFromJson(json['moisture']),
        harvestDate: dateFromJson(json['harvestDate']),
        description: json['description'],
        villageName: json['villageName'] ?? '',
        stateId: json['stateId'],
        districtId: json['districtId'],
        inspectionNote: json['inspectionNote'],
        files: [
          for (final e in json['files'] as List? ?? []) ListingFile.fromJson(e)
        ],
        msp: numberFromJson(json['msp']),
        ratings: [
          for (final e in json['ratings'] as List? ?? [])
            MarketRating.fromJson(e)
        ],
      );
}

/// What others have on sale of one crop in a region.
class CropAvailability {
  const CropAvailability({
    required this.cropId,
    required this.cropName,
    required this.farmers,
    required this.quantity,
    required this.lowest,
    required this.average,
    required this.highest,
  });

  final String cropId;
  final String cropName;
  final int farmers;
  final double quantity;
  final double lowest;
  final double average;
  final double highest;

  factory CropAvailability.fromJson(Map<String, dynamic> json) =>
      CropAvailability(
        cropId: json['cropId'],
        cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
        farmers: json['farmers'],
        quantity: numberFromJson(json['quantity'])!,
        lowest: numberFromJson(json['lowestPrice'])!,
        average: numberFromJson(json['averagePrice'])!,
        highest: numberFromJson(json['highestPrice'])!,
      );
}

class PriceSuggestion {
  const PriceSuggestion(
      {this.price, this.low, this.high, this.basis, this.samples = 0, this.msp});

  /// Null when nothing is known about the crop.
  final double? price;
  final double? low;
  final double? high;
  final PriceBasis? basis;
  final int samples;
  final double? msp;

  /// "From 5 recent sales · ₹2,000 to ₹2,400 per quintal"
  String explain(AppTexts texts) => [
        switch (basis) {
          PriceBasis.mandi => texts.marketBasisMandi('$samples'),
          PriceBasis.sales => texts.marketBasisSales('$samples'),
          PriceBasis.listings => texts.marketBasisListings('$samples'),
          PriceBasis.msp => texts.marketBasisMsp,
          null => '',
        },
        if (low != null && high != null && low != high)
          texts.marketPriceRange(formatMoney(low!), formatMoney(high!)),
      ].join(' · ');

  factory PriceSuggestion.fromJson(Map<String, dynamic> json) =>
      PriceSuggestion(
        price: numberFromJson(json['suggested']),
        low: numberFromJson(json['low']),
        high: numberFromJson(json['high']),
        basis: enumFromJson(PriceBasis.values, json['basis']),
        samples: json['samples'] ?? 0,
        msp: numberFromJson(json['msp']),
      );
}
