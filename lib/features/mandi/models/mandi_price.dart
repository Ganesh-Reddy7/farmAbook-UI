import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

typedef Json = Map<String, dynamic>;

DateTime? _date(dynamic value) => value == null ? null : DateTime.parse(value);

/// How much [change] is of the price before it.
double? percentChange(double? price, double? change) {
  if (price == null || change == null || price - change <= 0) return null;
  return change / (price - change) * 100;
}

/// Latest prices of a crop over the markets of a region, per quintal.
class CommodityPrice {
  const CommodityPrice({
    required this.id,
    required this.name,
    required this.englishName,
    this.cropId,
    this.farmCropIds = const [],
    this.markets = 0,
    this.lowest,
    this.average,
    this.highest,
    this.change,
    this.lastDate,
    this.followed = false,
  });

  final String id;

  /// In the language of the app, as far as it is known.
  final String name;

  /// The name used by the markets.
  final String englishName;

  /// Null when farmers do not list it in the E-Market like this.
  final String? cropId;

  /// Crops a farmer can have sown to get this price.
  final List<String> farmCropIds;
  final int markets;
  final double? lowest;
  final double? average;
  final double? highest;

  /// Difference to the market day before.
  final double? change;
  final DateTime? lastDate;
  final bool followed;

  /// The change in percent, or null when it is unknown.
  double? get changePercent => percentChange(average, change);

  bool get rising => (change ?? 0).round() > 0;
  bool get falling => (change ?? 0).round() < 0;

  bool matches(String search) {
    final text = search.trim().toLowerCase();
    return name.toLowerCase().contains(text) ||
        englishName.toLowerCase().contains(text);
  }

  factory CommodityPrice.fromJson(Json json) => CommodityPrice(
        id: json['id'],
        // In English the exact name of the market says more than the crop
        name: cropNameFrom(json['name'], json['displayName']),
        englishName: json['name'],
        cropId: json['cropId'],
        farmCropIds: [...?json['farmCropIds'] as List?],
        markets: json['markets'] ?? 0,
        lowest: numberFromJson(json['lowest']),
        average: numberFromJson(json['average']),
        highest: numberFromJson(json['highest']),
        change: numberFromJson(json['change']),
        lastDate: _date(json['lastDate']),
        followed: json['followed'] ?? false,
      );
}

class MandiOverview {
  const MandiOverview(
      {this.updatedOn,
      this.commodities = const [],
      this.followedWithoutPrice = const []});

  /// Day of the newest price, or null while there are none.
  final DateTime? updatedOn;
  final List<CommodityPrice> commodities;

  /// Favorites that have no recent price in the region.
  final List<CommodityPrice> followedWithoutPrice;

  /// Changes of 1 % and more, biggest first. Crops of one or two markets are
  /// left out, a single load can change their price a lot.
  List<CommodityPrice> get movers {
    final moved = [
      for (final c in commodities)
        if (c.markets >= 3 && (c.changePercent ?? 0).abs() >= 1) c
    ]..sort((a, b) => b.changePercent!.abs().compareTo(a.changePercent!.abs()));
    return moved.take(8).toList();
  }

  factory MandiOverview.fromJson(Json json) => MandiOverview(
        updatedOn: _date(json['updatedOn']),
        commodities: [
          for (final e in json['commodities'] as List)
            CommodityPrice.fromJson(e)
        ],
        followedWithoutPrice: [
          for (final e in json['followedWithoutPrice'] as List? ?? const [])
            CommodityPrice.fromJson(e)
        ],
      );
}

/// Latest price of one market.
class MarketPrice {
  const MarketPrice({
    required this.marketId,
    required this.market,
    required this.district,
    required this.state,
    required this.variety,
    required this.grade,
    required this.date,
    required this.low,
    required this.modal,
    required this.high,
    this.change,
  });

  final String marketId;
  final String market;
  final String district;
  final String state;
  final String variety;
  final String grade;
  final DateTime date;
  final double low;

  /// What most of the crop was sold for.
  final double modal;
  final double high;
  final double? change;

  double? get changePercent => percentChange(modal, change);

  String get place => district.isEmpty ? state : '$district, $state';

  /// Empty for the names that say nothing.
  String get kind => [
        for (final text in [variety, grade])
          if (text.isNotEmpty &&
              !const {'other', 'faq'}.contains(text.toLowerCase()))
            text
      ].join(' · ');

  factory MarketPrice.fromJson(Json json) => MarketPrice(
        marketId: json['marketId'],
        market: json['market'],
        district: json['district'] ?? '',
        state: json['state'],
        variety: json['variety'] ?? '',
        grade: json['grade'] ?? '',
        date: DateTime.parse(json['date']),
        low: numberFromJson(json['low'])!,
        modal: numberFromJson(json['modal'])!,
        high: numberFromJson(json['high'])!,
        change: numberFromJson(json['change']),
      );
}

class CommodityDetail {
  const CommodityDetail(
      {required this.commodity, this.msp, this.markets = const []});

  final CommodityPrice commodity;

  /// The government's support price.
  final double? msp;
  final List<MarketPrice> markets;

  /// How far the average is below the support price, or null.
  double? get belowSupport {
    final average = commodity.average;
    return msp == null || average == null || average >= msp!
        ? null
        : msp! - average;
  }

  factory CommodityDetail.fromJson(Json json) => CommodityDetail(
        commodity: CommodityPrice.fromJson(json['commodity']),
        msp: numberFromJson(json['msp']),
        markets: [
          for (final e in json['markets'] as List) MarketPrice.fromJson(e)
        ],
      );
}

class DayPrice {
  const DayPrice(
      {required this.date,
      required this.low,
      required this.average,
      required this.high});

  final DateTime date;
  final double low;
  final double average;
  final double high;

  factory DayPrice.fromJson(Json json) => DayPrice(
        date: DateTime.parse(json['date']),
        low: numberFromJson(json['low'])!,
        average: numberFromJson(json['average'])!,
        high: numberFromJson(json['high'])!,
      );
}

enum TrendSpan {
  month(30),
  quarter(90),
  year(365);

  const TrendSpan(this.days);
  final int days;

  String label(AppTexts texts) => texts.mandiDaysValue('$days');
}
