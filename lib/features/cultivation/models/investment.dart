import 'crop_cycle.dart';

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
          ? 'No description'
          : description.trim(),
      date: DateTime.tryParse(json['date'] ?? ''),
      cropName: json['cropName'],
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
        name: json['name'] ?? 'Worker',
        role: json['role'],
        wage: (json['wage'] as num?)?.toDouble() ?? 0,
        isPaid: json['paymentDone'] ?? false,
      );
}

/// A worker being entered in the form, not saved yet.
typedef NewWorker = ({String name, String role, double wage});

/// Total spent in one year (April to March).
class YearlyInvestment {
  const YearlyInvestment({required this.year, required this.total});

  final int year;
  final double total;

  factory YearlyInvestment.fromJson(Map<String, dynamic> json) =>
      YearlyInvestment(
        year: json['year'],
        total: (json['totalAmount'] as num).toDouble(),
      );
}
