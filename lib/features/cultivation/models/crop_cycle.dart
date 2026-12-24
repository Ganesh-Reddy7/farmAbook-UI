import 'package:farmabook/core/l10n/texts.dart';

import 'crop_name.dart';

enum Season {
  kharif('KHARIF'),
  rabi('RABI'),
  summer('SUMMER'),
  yearly('YEARLY');

  const Season(this.code);
  final String code;

  String label(AppTexts texts) => switch (this) {
        kharif => texts.seasonKharif,
        rabi => texts.seasonRabi,
        summer => texts.seasonSummer,
        yearly => texts.seasonYearly,
      };

  static Season fromCode(String code) =>
      values.firstWhere((season) => season.code == code);

  /// The season usually sown around [date].
  static Season around(DateTime date) => switch (date.month) {
        >= 6 && <= 9 => kharif,
        >= 3 && <= 5 => summer,
        _ => rabi,
      };
}

/// One crop on one parcel in one season.
class CropCycle {
  const CropCycle({
    required this.id,
    required this.parcelId,
    required this.year,
    required this.season,
    required this.cropId,
    required this.cropName,
    this.localName,
    this.area,
    this.sowingDate,
    this.totalInvestment = 0,
    this.totalReturns = 0,
    this.exceedsParcel = false,
  });

  final String id;
  final String parcelId;

  /// The year the season belongs to: 2026 means April 2026 to March 2027.
  final int year;
  final Season season;
  final String cropId;
  final String cropName;

  /// Name in the language of the parcel's state, when it differs.
  final String? localName;
  final double? area;
  final DateTime? sowingDate;
  final double totalInvestment;
  final double totalReturns;

  /// Only set in the reply to saving a cycle.
  final bool exceedsParcel;

  factory CropCycle.fromJson(Map<String, dynamic> json) {
    double? number(String key) => (json[key] as num?)?.toDouble();
    final name = cropNameFrom(json['cropName'], json['cropDisplayName']);
    final String? local = json['cropDisplayName'];
    return CropCycle(
      id: json['cycleId'],
      parcelId: json['parcelId'],
      year: json['year'],
      season: Season.fromCode(json['season']),
      cropId: json['cropId'],
      cropName: name,
      localName: local == name ? null : local,
      area: number('area'),
      sowingDate: DateTime.tryParse(json['sowingDate'] ?? ''),
      totalInvestment: number('totalInvestment') ?? 0,
      totalReturns: number('totalReturns') ?? 0,
      exceedsParcel: json['areaExceedsParcelSize'] ?? false,
    );
  }
}

/// How much of a parcel is free in one season, in acres.
class AreaAvailability {
  const AreaAvailability({required this.total, required this.available});

  /// Zero when the parcel's size in acres is unknown.
  final double total;

  /// Negative when the crops already exceed the parcel.
  final double available;

  factory AreaAvailability.fromJson(Map<String, dynamic> json) =>
      AreaAvailability(
        total: (json['parcelTotalArea'] as num).toDouble(),
        available: (json['availableArea'] as num).toDouble(),
      );
}
