import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/loan_service.dart';
import '../models/lent_loan_dto.dart';
import '../models/payment_history_dto.dart';

final loanServiceProvider = Provider((ref) => LoanService());

/// All loans of the user, lent and owed, open and closed. Every loan screen
/// reads this one list, so their totals always agree.
final loansProvider = FutureProvider.autoDispose<List<LentLoanDTO>>(
    (ref) => ref.watch(loanServiceProvider).getLoansForFarmer());

final loanPaymentsProvider = FutureProvider.autoDispose
    .family<List<PaymentHistoryDTO>, int>(
        (ref, loanId) => ref.watch(loanServiceProvider).getPaymentHistory(loanId));

/// Call after any change to a loan or its payments.
void refreshLoans(WidgetRef ref) {
  ref.invalidate(loansProvider);
  ref.invalidate(loanPaymentsProvider);
}

extension LoanTotals on Iterable<LentLoanDTO> {
  Iterable<LentLoanDTO> get openLent => where((l) => l.lent && !l.closed);
  Iterable<LentLoanDTO> get openDebts => where((l) => !l.lent && !l.closed);

  double get amountLeft => fold(0, (sum, loan) => sum + loan.amountLeft);
  double get interestDue => fold(0, (sum, loan) => sum + loan.interestDue);
}
