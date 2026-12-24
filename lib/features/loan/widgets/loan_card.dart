import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';

import '../models/lent_loan_dto.dart';
import '../screens/loan_detail_screen.dart';
import 'loan_style.dart';

/// One loan in a list. Opens its details.
class LoanCard extends StatelessWidget {
  const LoanCard({super.key, required this.loan, this.showKind = false});

  final LentLoanDTO loan;

  /// Says whether the money was lent or is owed, for mixed lists.
  final bool showKind;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final color = loan.closed ? Colors.grey : loanColor(lent: loan.lent);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final closedOn = loan.closedOn;
    final maturity = loan.closed
        ? closedOn == null
            ? context.texts.statusClosed
            : context.texts.closedOnDate(formatDate(closedOn))
        : maturityText(loan);
    return _LoanBox(
      loan: loan,
      color: color,
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(loan.closed ? Icons.done_all : Icons.person,
            color: color, size: 32),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.primaryText)),
              const SizedBox(height: 4),
              Text(
                  [
                    if (showKind) loan.lent ? context.texts.youLent : context.texts.youOwe,
                    context.texts
                        .ratePerMonth(formatNumber(loan.interestRate ?? 0)),
                  ].join(' · '),
                  style: small),
              if (maturity != null) ...[
                const SizedBox(height: 2),
                Text(maturity,
                    style: loan.maturesSoon
                        ? small.copyWith(color: Colors.orange)
                        : small),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _fitted(
                loanMoney(loan.closed ? loan.principal ?? 0 : loan.amountLeft),
                TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            if (!loan.closed) ...[
              const SizedBox(height: 4),
              _fitted(context.texts.plusInterest(loanMoney(loan.interestDue)), small),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _fitted(String text, TextStyle style) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: style));
}

/// Loan card of a fixed width, for a row that scrolls sideways.
class WideLoanCard extends StatelessWidget {
  const WideLoanCard({super.key, required this.loan});

  final LentLoanDTO loan;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 12, color: colors.secondaryText);
    return SizedBox(
      width: 280,
      child: _LoanBox(
        loan: loan,
        color: loanColor(lent: loan.lent),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(loan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small.copyWith(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 8),
            Text(context.texts
                        .ratePerMonth(formatNumber(loan.interestRate ?? 0)),
                style: small.copyWith(
                    color: colors.primaryText, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 8),
          Text(loanMoney(loan.amountLeft),
              style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              Text(context.texts.interestAmount(loanMoney(loan.interestDue)), style: small),
              if (maturityText(loan) case final maturity?)
                Text(maturity, style: small.copyWith(color: Colors.orange)),
            ],
          ),
        ]),
      ),
    );
  }
}

/// Tinted box with a border in the loan's colour.
class _LoanBox extends StatelessWidget {
  const _LoanBox({
    required this.loan,
    required this.color,
    required this.child,
    this.margin = EdgeInsets.zero,
  });

  final LentLoanDTO loan;
  final Color color;
  final EdgeInsets margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: margin,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border:
                Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.08),
                color.withValues(alpha: 0.02),
              ],
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () => Navigator.of(context)
                .push(SlideFromRightRoute(page: LoanDetailScreen(loan: loan))),
            child: Padding(padding: const EdgeInsets.all(14), child: child),
          ),
        ),
      ),
    );
  }
}
