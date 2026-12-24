import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';

import '../models/lent_loan_dto.dart';
import '../providers/loan_providers.dart';
import '../widgets/loan_card.dart';
import '../widgets/loan_style.dart';
import '../widgets/loans_view.dart';
import 'interest_calculator_screen.dart';

/// First tab of Loan Management: what needs attention, then the totals.
class LoanSummaryScreen extends StatelessWidget {
  const LoanSummaryScreen({
    super.key,
    required this.onOpenLent,
    required this.onOpenDebt,
    required this.onOpenMaturity,
  });

  /// Loans listed here before "See all".
  static const _shownSoon = 3;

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
      if (soon.isNotEmpty) ...[
        Row(children: [
          const Expanded(child: SectionTitle('Maturing soon')),
          if (soon.length > _shownSoon)
            TextButton(
              onPressed: onOpenMaturity,
              child: Text('See all ${soon.length}',
                  style: TextStyle(color: colors.accent)),
            ),
        ]),
        for (final loan in soon.take(_shownSoon))
          LoanCard(loan: loan, showKind: true),
      ],
      const SectionTitle('Open loans'),
      if (lent.isNotEmpty)
        _LoanTotalsCard(
            title: 'You lent', loans: lent, lent: true, onTap: onOpenLent),
      if (debts.isNotEmpty)
        _LoanTotalsCard(
            title: 'You owe', loans: debts, lent: false, onTap: onOpenDebt),
      if (lent.isNotEmpty && debts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
              net < 0
                  ? 'If every loan were settled today, you would pay '
                      '${loanMoney(-net)} more than you get.'
                  : 'If every loan were settled today, you would get '
                      '${loanMoney(net)} more than you pay.',
              style: TextStyle(fontSize: 14, color: colors.secondaryText)),
        ),
    ];
  }
}

/// Loans without a maturity date come last.
int byMaturity(LentLoanDTO a, LentLoanDTO b) =>
    (a.maturesOn ?? DateTime(9999)).compareTo(b.maturesOn ?? DateTime(9999));

/// Principal and interest of all open loans of one kind.
class _LoanTotalsCard extends StatelessWidget {
  const _LoanTotalsCard({
    required this.title,
    required this.loans,
    required this.lent,
    required this.onTap,
  });

  final String title;
  final List<LentLoanDTO> loans;
  final bool lent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final color = loanColor(lent: lent);
    final principal = loans.amountLeft;
    final interest = loans.interestDue;
    final total = principal + interest;
    return SurfaceCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
                '$title · ${loans.length} ${loans.length == 1 ? 'loan' : 'loans'}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
          ),
          const SizedBox(width: 8),
          Text(loanMoney(total),
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: total == 0 ? 0 : principal / total,
            color: color,
            backgroundColor: total == 0 ? colors.border : Colors.orange,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 20, runSpacing: 6, children: [
          _legend(context, color, 'Principal', principal),
          _legend(context, Colors.orange, 'Interest', interest),
        ]),
      ]),
    );
  }

  Widget _legend(
      BuildContext context, Color color, String label, double value) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.circle, size: 9, color: color),
      const SizedBox(width: 6),
      Text('$label ${loanMoney(value)}',
          style: TextStyle(
              fontSize: 13, color: appColorsOf(context).secondaryText)),
    ]);
  }
}
