import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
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
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final closedOn = loan.closedOn;
    final maturity = loan.closed
        ? 'Closed${closedOn == null ? '' : ' ${formatDate(closedOn)}'}'
        : maturityText(loan);
    return SurfaceCard(
      onTap: () => Navigator.of(
        context,
      ).push(SlideFromRightRoute(page: LoanDetailScreen(loan: loan))),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (showKind) loan.lent ? 'You lent' : 'You owe',
                    '${formatNumber(loan.interestRate ?? 0)}% a month',
                  ].join(' · '),
                  style: small,
                ),
                if (maturity != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    maturity,
                    style: loan.maturesSoon
                        ? small.copyWith(color: Colors.orange)
                        : small,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _fitted(
                  loanMoney(
                    loan.closed ? loan.principal ?? 0 : loan.amountLeft,
                  ),
                  TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: loan.closed
                        ? colors.secondaryText
                        : loanColor(lent: loan.lent),
                  ),
                ),
                if (!loan.closed) ...[
                  const SizedBox(height: 4),
                  _fitted('+ ${loanMoney(loan.interestDue)} interest', small),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fitted(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: style),
  );
}
