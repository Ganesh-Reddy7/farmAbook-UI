import 'dart:developer';

import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/session/session_manager.dart';

import '../models/lent_loan_dto.dart';
import '../models/payment_history_dto.dart';

/// Screens expect `false` or an empty list when a call fails, so errors are
/// logged here rather than thrown.
class LoanService {
  LoanService({this.api = const ApiClient()});

  final ApiClient api;

  Future<bool> addLentLoan({
    required String source,
    required double amount,
    required double interest,
    required DateTime startDate,
    required int maturityYears,
    required String description,
    required bool isGiven,
  }) =>
      _succeeds('add loan', () async {
        await api.post('/loans', body: {
          'farmerId': await SessionManager.requireFarmerId(),
          'source': source,
          'principal': amount,
          'interestRate': interest,
          'startDate': _formatDate(startDate),
          'maturityPeriodYears': maturityYears,
          'description': description,
          'isGiven': isGiven,
        });
      });

  Future<List<LentLoanDTO>> getLentLoansForFarmer({required bool isGiven}) =>
      _list('fetch loans by type', LentLoanDTO.fromJson, () async {
        final farmerId = await SessionManager.requireFarmerId();
        return api.get('/loans/farmer/$farmerId/type',
            query: {'isGiven': isGiven});
      });

  Future<List<LentLoanDTO>> getLoansForFarmer() =>
      _list('fetch loans', LentLoanDTO.fromJson, () async {
        final farmerId = await SessionManager.requireFarmerId();
        return api.get('/loans/farmer/$farmerId');
      });

  Future<bool> addPayment(int loanId, double amount, DateTime date) =>
      _succeeds(
          'add payment',
          () => api.post('/loans/payment', body: {
                'amount': amount,
                'paymentDate': _formatDate(date),
                'id': loanId,
              }));

  Future<bool> closeLoan(int loanId) =>
      _succeeds('close loan', () => api.put('/loans/$loanId/close'));

  Future<List<PaymentHistoryDTO>> getPaymentHistory(int loanId) => _list(
      'fetch payment history',
      PaymentHistoryDTO.fromJson,
      () => api.get('/loans/$loanId/raw-payments'));

  Future<bool> _succeeds(String action, Future<void> Function() call) async {
    try {
      await call();
      return true;
    } catch (e) {
      log('Failed to $action: $e');
      return false;
    }
  }

  Future<List<T>> _list<T>(
    String action,
    T Function(Map<String, dynamic>) fromJson,
    Future<dynamic> Function() call,
  ) async {
    try {
      final data = await call() as List;
      return data.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      log('Failed to $action: $e');
      return [];
    }
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;
}
