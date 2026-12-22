class TractorYearlyStats {
  final int year;
  final double totalExpenses;
  final double totalReturns;
  final double fuelLitres;
  final double acresWorked;

  TractorYearlyStats({
    required this.year,
    required this.totalExpenses,
    required this.totalReturns,
    required this.fuelLitres,
    required this.acresWorked,
  });

  factory TractorYearlyStats.fromJson(Map<String, dynamic> json) {
    return TractorYearlyStats(
      year: json["year"],
      totalExpenses: (json["totalExpenses"] ?? 0).toDouble(),
      totalReturns: (json["totalReturns"] ?? 0).toDouble(),
      fuelLitres: (json["fuelLitres"] ?? 0).toDouble(),
      acresWorked: (json["acresWorked"] ?? 0).toDouble(),
    );
  }
}
