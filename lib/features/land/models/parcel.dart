/// Units the backend can convert to acres in every state. It also accepts
/// guntha, bigha, kanal and marla, but does not convert those yet, which would
/// leave the parcel without a usable size.
enum AreaUnit {
  acre('ACRE', 'Acres'),
  hectare('HECTARE', 'Hectares'),
  cent('CENT', 'Cents'),
  squareFeet('SQUARE_FEET', 'Square feet'),
  squareMeter('SQUARE_METER', 'Square metres');

  const AreaUnit(this.code, this.label);
  final String code;
  final String label;
}

enum OwnershipType {
  owned('OWNED', 'Owned'),
  leased('LEASED', 'Leased'),
  sharecropped('SHARECROPPED', 'Sharecropped'),
  sharedFamily('SHARED_FAMILY', 'Shared family land'),
  governmentAllotted('GOVERNMENT_ALLOTTED', 'Government allotted'),
  disputed('DISPUTED', 'Disputed');

  const OwnershipType(this.code, this.label);
  final String code;
  final String label;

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
      : '$villageName · Survey $surveyNumber';

  factory Parcel.fromJson(Map<String, dynamic> json) => Parcel(
        id: json['parcelId'],
        villageName: json['villageName'] ?? 'Unknown village',
        districtName: json['districtName'],
        surveyNumber: json['surveyNumber'],
        areaInAcres: (json['areaInAcres'] as num?)?.toDouble(),
        ownership: OwnershipType.fromCode(json['ownershipType']),
      );
}
