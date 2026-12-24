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
  if (!loan.maturesSoon) return 'Matures ${formatDate(date)}';
  final days = DateUtils.dateOnly(date)
      .difference(DateUtils.dateOnly(DateTime.now()))
      .inHours;
  // Rounded, because a day is 23 or 25 hours long when clocks change
  return switch ((days / 24).round()) {
    < 0 => 'Matured ${formatDate(date)}',
    0 => 'Matures today',
    1 => 'Matures tomorrow',
    final left => 'Matures in $left days',
  };
}
