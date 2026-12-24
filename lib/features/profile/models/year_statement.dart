import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/cultivation/models/profit_report.dart';
import 'package:farmabook/features/loan/models/lent_loan_dto.dart';
import 'package:farmabook/features/loan/providers/loan_providers.dart';
import 'package:farmabook/features/tractor/models/tractor_yearly_stats.dart';

/// Crops and tractor of one year together, with the loans as they are today.
class YearStatement {
  YearStatement({
    required this.year,
    required this.farm,
    required this.tractor,
    required Iterable<LentLoanDTO> loans,
  })  : lent = loans.openLent.fold(0, (sum, loan) => sum + loan.totalDue),
        owed = loans.openDebts.fold(0, (sum, loan) => sum + loan.totalDue);

  final int year;
  final YearReport? farm;
  final TractorYearlyStats tractor;

  /// Open loans with interest up to today.
  final double lent;
  final double owed;

  double get cropReturns => farm?.returns ?? 0;
  double get cropInvestment => farm?.investment ?? 0;
  double get cropProfit => cropReturns - cropInvestment;
  double get tractorProfit => tractor.totalReturns - tractor.totalExpenses;

  double get income => cropReturns + tractor.totalReturns;
  double get spending => cropInvestment + tractor.totalExpenses;
  double get profit => income - spending;

  bool get empty => income == 0 && spending == 0;

  /// Plain text for sharing.
  String toText({required String name, required DateTime today}) {
    String money(double value) => formatMoney(value.round());
    final t = appTexts;
    String line(String label, double value) => t.labelValue(label, money(value));
    return [
      t.statementTitle(financialYearLabel(year)),
      if (name.isNotEmpty) name,
      '',
      line(t.income, income),
      line(t.spending, spending),
      line(profit < 0 ? t.loss : t.profit, profit.abs()),
      '',
      t.crops,
      line(t.returns, cropReturns),
      line(t.investment, cropInvestment),
      '',
      t.tabTractor,
      line(t.returns, tractor.totalReturns),
      line(t.expenses, tractor.totalExpenses),
      '',
      t.openLoansOn(formatDate(today)),
      line(t.youLent, lent),
      line(t.youOwe, owed),
    ].join('\n');
  }
}
