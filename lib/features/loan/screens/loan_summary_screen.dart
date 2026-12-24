import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';

import '../models/lent_loan_dto.dart';
import '../providers/loan_providers.dart';
import '../widgets/loan_card.dart';
import '../widgets/loan_pie_card.dart';
import '../widgets/loan_style.dart';
import '../widgets/loans_view.dart';
import 'interest_calculator_screen.dart';

/// First tab of Loan Management: charts of the open loans, then the loans.
class LoanSummaryScreen extends StatelessWidget {
  const LoanSummaryScreen({
    super.key,
    required this.onOpenLent,
    required this.onOpenDebt,
    required this.onOpenMaturity,
  });

  final VoidCallback onOpenLent;
  final VoidCallback onOpenDebt;
  final VoidCallback onOpenMaturity;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return LoansView(
      floatingButton: FloatingActionButton(
        heroTag: 'interest-calculator',
        tooltip: context.texts.interestCalculator,
        backgroundColor: colors.accent,
        onPressed: () => Navigator.of(context)
            .push(SlideFromRightRoute(page: const InterestCalculatorScreen())),
        child: const Icon(Icons.calculate, color: Colors.black87),
      ),
      builder: (loans) => _content(context, loans),
    );
  }

  List<Widget> _content(BuildContext context, List<LentLoanDTO> loans) {
    final colors = appColorsOf(context);
    final lent = loans.openLent.toList();
    final debts = loans.openDebts.toList();
    if (lent.isEmpty && debts.isEmpty) {
      return [
        StateMessage(
          icon: Icons.handshake_outlined,
          message: context.texts.noOpenLoans,
        ),
      ];
    }
    final soon = loans.where((loan) => loan.maturesSoon).toList()
      ..sort(byMaturity);
    final net = lent.amountLeft +
        lent.interestDue -
        debts.amountLeft -
        debts.interestDue;
    return [
      LoanPieCard(
        title: context.texts.loanDistribution,
        totalLabel: context.texts.totalLoans,
        format: (count) => '${count.round()}',
        slices: [
          (
            label: context.texts.lent,
            value: lent.length.toDouble(),
            color: Colors.greenAccent.shade400,
          ),
          (
            label: context.texts.debt,
            value: debts.length.toDouble(),
            color: Colors.redAccent,
          ),
        ],
      ),
      LoanPieCard(
        title: context.texts.lentBreakdown,
        totalLabel: context.texts.total,
        format: loanMoney,
        slices: [
          (label: context.texts.principal, value: lent.amountLeft, color: Colors.blueAccent),
          (
            label: context.texts.interest,
            value: lent.interestDue,
            color: Colors.orangeAccent,
          ),
        ],
      ),
      LoanPieCard(
        title: context.texts.debtBreakdown,
        totalLabel: context.texts.total,
        format: loanMoney,
        slices: [
          (label: context.texts.principal, value: debts.amountLeft, color: Colors.redAccent),
          (
            label: context.texts.interest,
            value: debts.interestDue,
            color: Colors.purpleAccent,
          ),
        ],
      ),
      if (lent.isNotEmpty && debts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
              net < 0
                  ? context.texts.settleYouPay(loanMoney(-net))
                  : context.texts.settleYouGet(loanMoney(net)),
              style: TextStyle(fontSize: 14, color: colors.secondaryText)),
        ),
      _LoanRow(title: context.texts.lentLoans, loans: lent, onSeeAll: onOpenLent),
      _LoanRow(title: context.texts.debtLoans, loans: debts, onSeeAll: onOpenDebt),
      _LoanRow(
          title: context.texts.nearMaturityLoans, loans: soon, onSeeAll: onOpenMaturity),
    ];
  }
}

/// Loans without a maturity date come last.
int byMaturity(LentLoanDTO a, LentLoanDTO b) =>
    (a.maturesOn ?? DateTime(9999)).compareTo(b.maturesOn ?? DateTime(9999));

/// The first loans of a kind in a row that scrolls sideways.
class _LoanRow extends StatelessWidget {
  const _LoanRow({
    required this.title,
    required this.loans,
    required this.onSeeAll,
  });

  static const _shown = 5;

  final String title;
  final List<LentLoanDTO> loans;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (loans.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: SectionTitle(title)),
        TextButton(
          onPressed: onSeeAll,
          child: Text(context.texts.seeAll,
              style: TextStyle(color: appColorsOf(context).accent)),
        ),
      ]),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // The same height for all cards of the row
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final loan in loans.take(_shown)) WideLoanCard(loan: loan),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
    ]);
  }
}
