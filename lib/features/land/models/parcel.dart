import 'package:farmabook/core/l10n/texts.dart';
/// Bigha, kanal and marla differ by state, so ask the backend which units it
/// can convert to acres (`ParcelService.getAreaUnits`) before offering them.
enum AreaUnit {
  acre('ACRE'),
  hectare('HECTARE'),
  guntha('GUNTHA'),
  bigha('BIGHA'),
  kanal('KANAL'),
  marla('MARLA'),
  cent('CENT'),
  squareFeet('SQUARE_FEET'),
  squareMeter('SQUARE_METER');

  const AreaUnit(this.code);
  final String code;

  String label(AppTexts texts) => switch (this) {
        acre => texts.unitAcre,
        hectare => texts.unitHectare,
        guntha => texts.unitGuntha,
        bigha => texts.unitBigha,
        kanal => texts.unitKanal,
        marla => texts.unitMarla,
        cent => texts.unitCent,
        squareFeet => texts.unitSquareFeet,
        squareMeter => texts.unitSquareMeter,
      };

  /// The same size in every state, so always safe to offer.
  static const everywhere = [acre, hectare, cent, squareFeet, squareMeter];
}

enum OwnershipType {
  owned('OWNED'),
  leased('LEASED'),
  sharecropped('SHARECROPPED'),
  sharedFamily('SHARED_FAMILY'),
  governmentAllotted('GOVERNMENT_ALLOTTED'),
  disputed('DISPUTED');

  const OwnershipType(this.code);
  final String code;

  String label(AppTexts texts) => switch (this) {
        owned => texts.ownOwned,
        leased => texts.ownLeased,
        sharecropped => texts.ownSharecropped,
        sharedFamily => texts.ownSharedFamily,
        governmentAllotted => texts.ownGovernment,
        disputed => texts.ownDisputed,
      };

  static OwnershipType? fromCode(String? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

/// A piece of land, as returned by `/parcels/getParcels`.
class Parcel {
  const Parcel({
    required this.id,
    required this.villageName,
    this.districtName,
    this.surveyNumber,
    this.areaInAcres,
    this.ownership,
  });

  final String id;
  final String villageName;
  final String? districtName;
  final String? surveyNumber;

  /// Null when the backend could not convert the unit.
  final double? areaInAcres;
  final OwnershipType? ownership;

  /// "Kothur · Survey 12/A"
  String get title => surveyNumber == null || surveyNumber!.isEmpty
      ? villageName
      : appTexts.surveyTitle(villageName, surveyNumber!);

  factory Parcel.fromJson(Map<String, dynamic> json) => Parcel(
        id: json['parcelId'],
        villageName: json['villageName'] ?? appTexts.unknownVillage,
        districtName: json['districtName'],
        surveyNumber: json['surveyNumber'],
        areaInAcres: (json['areaInAcres'] as num?)?.toDouble(),
        ownership: OwnershipType.fromCode(json['ownershipType']),
      );
}
