import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/session/session_manager.dart';

import '../models/interest_history.dart';
import '../models/interest_response.dart';

/// Errors are thrown as ApiException; the calculator provider shows them.
class InterestService {
  InterestService({this.api = const ApiClient()});

  final ApiClient api;

  Future<InterestResult> calculateSimpleInterest({
    required double principal,
    required double rate,
    required int timeInMonths,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final data = await api.post('/interest/simple', body: {
      'principal': principal,
      'rate': rate,
      'timeInMonths': timeInMonths,
      'startDate': _formatDate(startDate),
      'endDate': _formatDate(endDate),
      'type': 'SIMPLE',
      'farmerId': await SessionManager.requireFarmerId(),
    });
    return InterestResult.fromJson(data);
  }

  Future<InterestResult> calculateCompoundInterest({
    required double principal,
    required double rate,
    required int timeInMonths,
    required DateTime startDate,
    required DateTime endDate,
    required int compoundingFrequency,
  }) async {
    final data = await api.post('/interest/compound', body: {
      'principal': principal,
      'rate': rate,
      'timeInMonths': timeInMonths,
      'startDate': _formatDate(startDate),
      'endDate': _formatDate(endDate),
      'compoundingFrequency': compoundingFrequency,
      'type': 'COMPOUND',
      'farmerId': await SessionManager.requireFarmerId(),
    });
    return InterestResult.fromJson(data);
  }

  Future<List<InterestHistory>> getInterestHistory() async {
    final farmerId = await SessionManager.requireFarmerId();
    // "histroy" is how the backend spells this path
    final List list = await api.get('/interest/histroy/$farmerId') ?? [];
    return list.map((e) => InterestHistory.fromJson(e)).toList();
  }

  Future<void> deleteHistory(int id) => api.delete('/interest/deleteHistory/$id');

  Future<void> clearHistory() async {
    final farmerId = await SessionManager.requireFarmerId();
    await api.delete('/interest/deleteHistory/farmer/$farmerId');
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;
}
