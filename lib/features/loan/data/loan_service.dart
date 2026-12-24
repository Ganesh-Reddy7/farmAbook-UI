import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/session/session_manager.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/lent_loan_dto.dart';
import '../models/payment_history_dto.dart';

/// Errors are thrown as ApiException; the screens show them.
class LoanService {
  LoanService({this.api = const ApiClient()});

  final ApiClient api;

  /// [interest] is in percent per month. Without [maturityYears] the loan has
  /// no maturity date.
  Future<void> addLoan({
    required String source,
    required double amount,
    required double interest,
    required DateTime startDate,
    required int? maturityYears,
    required String description,
    required bool isGiven,
  }) async {
    await api.post('/loans', body: {
      'farmerId': await SessionManager.requireFarmerId(),
      'source': source,
      'principal': amount,
      'interestRate': interest,
      'startDate': apiDate(startDate),
      'maturityPeriodYears': maturityYears ?? 0,
      'description': description,
      'isGiven': isGiven,
    });
  }

  Future<List<LentLoanDTO>> getLoansForFarmer() async {
    final farmerId = await SessionManager.requireFarmerId();
    return _list(await api.get('/loans/farmer/$farmerId'), LentLoanDTO.fromJson);
  }

  /// Returns the loan as it is after the payment. A loan that is fully paid
  /// back is closed by the backend.
  Future<LentLoanDTO> addPayment(
          int loanId, double amount, DateTime date) async =>
      LentLoanDTO.fromJson(await api.post('/loans/payment', body: {
        'amount': amount,
        'paymentDate': apiDate(date),
        'id': loanId,
      }));

  Future<void> closeLoan(int loanId) => api.put('/loans/$loanId/close');

  Future<List<PaymentHistoryDTO>> getPaymentHistory(int loanId) async => _list(
      await api.get('/loans/$loanId/raw-payments'), PaymentHistoryDTO.fromJson);

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) =>
      [for (final row in data as List? ?? []) fromJson(row)];
}
