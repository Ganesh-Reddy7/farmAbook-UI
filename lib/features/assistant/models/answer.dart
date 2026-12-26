import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/features/cultivation/models/crop_cycle.dart';
import 'package:farmabook/features/cultivation/models/crop_name.dart';

/// What a question is about, as in the backend.
enum Topic {
  summary,
  profit,
  spending,
  earnings,
  crops,
  unpaid,
  loansTaken,
  loansGiven,
  sown,
  compare,
  other;

  /// The questions to tap. They need no AI.
  static const suggested = [
    summary, profit, crops, unpaid, loansTaken, loansGiven, sown, compare, //
  ];

  String question(AppTexts texts) => switch (this) {
        summary => texts.askSummary,
        profit || spending || earnings => texts.askProfit,
        crops => texts.askCrops,
        unpaid => texts.askUnpaid,
        loansTaken => texts.askLoansTaken,
        loansGiven => texts.askLoansGiven,
        sown => texts.askSown,
        compare => texts.askCompare,
        other => '',
      };
}

/// The figures that answer a question. The sentences are written by the app.
class Answer {
  const Answer({
    required this.topic,
    this.year,
    this.onlyTheseCrops = false,
    this.missingCrop,
    this.spent,
    this.earned,
    this.profit,
    this.unpaid,
    this.owed,
    this.owedInterest,
    this.lent,
    this.lentInterest,
    this.rows = const [],
  });

  final Topic topic;

  /// The year it starts in, null for all years.
  final int? year;

  /// The question named crops, and the figures are only of them.
  final bool onlyTheseCrops;

  /// A crop without records that was asked for.
  final String? missingCrop;
  final double? spent;
  final double? earned;
  final double? profit;
  final double? unpaid;
  final double? owed;
  final double? owedInterest;
  final double? lent;
  final double? lentInterest;
  final List<AnswerRow> rows;

  /// Unpaid work and loans are those of today, not of a year.
  bool get hasPeriod => switch (topic) {
        Topic.unpaid ||
        Topic.loansTaken ||
        Topic.loansGiven ||
        Topic.compare ||
        Topic.other =>
          false,
        _ => true,
      };

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
        topic: enumFromJson(Topic.values, json['topic']) ?? Topic.other,
        year: json['year'],
        onlyTheseCrops: json['onlyTheseCrops'] ?? false,
        missingCrop: json['missingCrop'] == null
            ? null
            : cropNameFrom(json['missingCrop'], json['missingCropDisplayName']),
        spent: numberFromJson(json['spent']),
        earned: numberFromJson(json['earned']),
        profit: numberFromJson(json['profit']),
        unpaid: numberFromJson(json['unpaid']),
        owed: numberFromJson(json['owed']),
        owedInterest: numberFromJson(json['owedInterest']),
        lent: numberFromJson(json['lent']),
        lentInterest: numberFromJson(json['lentInterest']),
        rows: [
          for (final row in json['rows'] as List? ?? []) AnswerRow.fromJson(row)
        ],
      );
}

/// A crop, a year, an unpaid expense or a loan.
class AnswerRow {
  const AnswerRow({
    this.crop,
    this.name,
    this.workers = const [],
    this.year,
    this.season,
    this.area,
    this.date,
    this.spent,
    this.earned,
    this.profit,
    this.amount,
    this.interest,
  });

  final String? crop;
  final String? name;
  final List<String> workers;
  final int? year;
  final Season? season;
  final double? area;
  final DateTime? date;
  final double? spent;
  final double? earned;
  final double? profit;
  final double? amount;
  final double? interest;

  factory AnswerRow.fromJson(Map<String, dynamic> json) => AnswerRow(
        crop: json['cropName'] == null
            ? null
            : cropNameFrom(json['cropName'], json['cropDisplayName']),
        name: json['name'],
        workers: [for (final name in json['workers'] as List? ?? []) '$name'],
        year: json['year'],
        season: enumFromJson(Season.values, json['season']),
        area: numberFromJson(json['area']),
        date: dateFromJson(json['date']),
        spent: numberFromJson(json['spent']),
        earned: numberFromJson(json['earned']),
        profit: numberFromJson(json['profit']),
        amount: numberFromJson(json['amount']),
        interest: numberFromJson(json['interest']),
      );
}
