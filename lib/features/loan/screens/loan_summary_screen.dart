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
        tooltip: 'Interest calculator',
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
      return const [
        StateMessage(
          icon: Icons.handshake_outlined,
          message: 'No open loans. Add money you lent in the Lent tab, or '
              'money you borrowed in the Debt tab.',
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
        title: 'Loan distribution',
        totalLabel: 'Total loans',
        format: (count) => '${count.round()}',
        slices: [
          (
            label: 'Lent',
            value: lent.length.toDouble(),
            color: Colors.greenAccent.shade400,
          ),
          (
            label: 'Debt',
            value: debts.length.toDouble(),
            color: Colors.redAccent,
          ),
        ],
      ),
      LoanPieCard(
        title: 'Lent breakdown',
        totalLabel: 'Total',
        format: loanMoney,
        slices: [
          (label: 'Principal', value: lent.amountLeft, color: Colors.blueAccent),
          (
            label: 'Interest',
            value: lent.interestDue,
            color: Colors.orangeAccent,
          ),
        ],
      ),
      LoanPieCard(
        title: 'Debt breakdown',
        totalLabel: 'Total',
        format: loanMoney,
        slices: [
          (label: 'Principal', value: debts.amountLeft, color: Colors.redAccent),
          (
            label: 'Interest',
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
                  ? 'If every loan were settled today, you would pay '
                      '${loanMoney(-net)} more than you get.'
                  : 'If every loan were settled today, you would get '
                      '${loanMoney(net)} more than you pay.',
              style: TextStyle(fontSize: 14, color: colors.secondaryText)),
        ),
      _LoanRow(title: 'Lent loans', loans: lent, onSeeAll: onOpenLent),
      _LoanRow(title: 'Debt loans', loans: debts, onSeeAll: onOpenDebt),
      _LoanRow(
          title: 'Near maturity loans', loans: soon, onSeeAll: onOpenMaturity),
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
          child: Text('See all',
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
