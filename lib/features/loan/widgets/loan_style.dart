import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:flutter/material.dart';

import '../models/lent_loan_dto.dart';

/// Green for money the user lent, red for money the user owes.
Color loanColor({required bool lent}) => lent ? Colors.green : Colors.redAccent;

/// Interest can run into fractions of a paisa; whole rupees are enough to read.
String loanMoney(double value) => formatMoney(value.round());

/// "Matures in 12 days", or null when the loan has no maturity date.
String? maturityText(LentLoanDTO loan) {
  final date = loan.maturesOn;
  if (date == null) return null;
  if (!loan.maturesSoon) return appTexts.maturesOn(formatDate(date));
  final days = DateUtils.dateOnly(date)
      .difference(DateUtils.dateOnly(DateTime.now()))
      .inHours;
  // Rounded, because a day is 23 or 25 hours long when clocks change
  return switch ((days / 24).round()) {
    < 0 => appTexts.maturedOn(formatDate(date)),
    0 => appTexts.maturesToday,
    1 => appTexts.maturesTomorrow,
    final left => appTexts.maturesInDays('$left'),
  };
}
