import 'package:farmabook/core/l10n/texts.dart';
import 'crop_cycle.dart';
import 'crop_name.dart';

/// Money spent on a crop cycle: a single expense, or the wages of workers.
class Investment {
  const Investment({
    required this.id,
    required this.amount,
    required this.unpaid,
    required this.description,
    this.date,
    this.cropName,
    this.season,
    this.cropYear,
  });

  final String id;
  final double amount;
  final double unpaid;
  final String description;
  final DateTime? date;
  final String? cropName;
  final Season? season;

  /// The year of the crop, which can differ from the year of [date].
  final int? cropYear;

  bool get isPaid => unpaid <= 0;

  factory Investment.fromJson(Map<String, dynamic> json) {
    final String? description = json['description'];
    return Investment(
      id: json['investmentId'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      unpaid: (json['remainingAmount'] as num?)?.toDouble() ?? 0,
      description: description == null || description.trim().isEmpty
          ? appTexts.noDescription
          : description.trim(),
      date: DateTime.tryParse(json['date'] ?? ''),
      cropName: json['cropName'] == null
          ? null
          : cropNameFrom(json['cropName'], json['cropDisplayName']),
      season: json['season'] == null ? null : Season.fromCode(json['season']),
      cropYear: json['year'],
    );
  }
}

class Worker {
  const Worker({
    required this.id,
    required this.name,
    this.role,
    required this.wage,
    required this.isPaid,
  });

  final String id;
  final String name;
  final String? role;
  final double wage;
  final bool isPaid;

  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
        id: json['workerId'],
        name: json['name'] ?? appTexts.worker,
        role: json['role'],
        wage: (json['wage'] as num?)?.toDouble() ?? 0,
        isPaid: json['paymentDone'] ?? false,
      );
}

/// A worker being entered in the form, not saved yet.
typedef NewWorker = ({String name, String role, double wage});
