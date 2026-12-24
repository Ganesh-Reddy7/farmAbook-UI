import 'crop_name.dart';

/// Totals of one year (April to March).
class YearReport {
  const YearReport({
    required this.year,
    required this.investment,
    required this.unpaid,
    required this.returns,
    required this.profit,
    required this.profitPercentage,
  });

  final int year;
  final double investment;
  final double unpaid;
  final double returns;

  /// Negative for a loss.
  final double profit;

  /// Zero when nothing was invested.
  final double profitPercentage;

  factory YearReport.fromJson(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num).toDouble();
    return YearReport(
      year: json['year'],
      investment: number('totalInvestment'),
      unpaid: number('totalRemaining'),
      returns: number('totalReturns'),
      profit: number('profitOrLoss'),
      profitPercentage: number('profitPercentage'),
    );
  }
}

class CropProfit {
  const CropProfit({
    required this.cropId,
    required this.cropName,
    required this.investment,
    required this.returns,
    required this.quantity,
    required this.profit,
  });

  final String cropId;
  final String cropName;
  final double investment;
  final double returns;
  final double quantity;
  final double profit;

  factory CropProfit.fromJson(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num).toDouble();
    return CropProfit(
      cropId: json['cropId'],
      cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
      investment: number('totalInvestment'),
      returns: number('totalReturns'),
      quantity: number('totalProduction'),
      profit: number('profit'),
    );
  }
}

class CropProfitReport {
  const CropProfitReport({required this.best, required this.lowest});

  /// Highest profit first.
  final List<CropProfit> best;

  /// Lowest profit first, without the crops already in [best]. Empty when
  /// there are only a few crops.
  final List<CropProfit> lowest;

  factory CropProfitReport.fromJson(Map<String, dynamic> json) {
    List<CropProfit> crops(String key) => [
          for (final crop in json[key] as List) CropProfit.fromJson(crop),
        ];
    final best = crops('topCrops');
    final ids = {for (final crop in best) crop.cropId};
    return CropProfitReport(
      best: best,
      lowest: crops('lowCrops').where((c) => !ids.contains(c.cropId)).toList(),
    );
  }
}
