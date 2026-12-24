import 'crop_cycle.dart';
import 'crop_name.dart';

/// Money earned from a crop cycle, with the quantity sold.
class CropReturn {
  const CropReturn({
    required this.id,
    required this.date,
    required this.amount,
    required this.quantity,
    this.description,
    required this.cropName,
    required this.season,
  });

  final String id;
  final DateTime date;
  final double amount;

  /// Zero when it was not entered.
  final double quantity;
  final String? description;
  final String cropName;
  final Season season;

  factory CropReturn.fromJson(Map<String, dynamic> json) => CropReturn(
        id: json['returnId'],
        date: DateTime.parse(json['date']),
        amount: (json['amount'] as num).toDouble(),
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        description: json['description'],
        cropName: cropNameFrom(json['cropName'], json['cropDisplayName']),
        season: Season.fromCode(json['season']),
      );
}
