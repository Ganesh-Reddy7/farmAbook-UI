import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/session/session_manager.dart';

import '../models/tractor_yearly_stats.dart';

class TractorRepository {
  TractorRepository({this.api = const ApiClient()});

  final ApiClient api;

  Future<TractorYearlyStats> fetchYearlyStats({required int year}) async {
    final data = await api.get('/tractor/yearly-stats', query: {
      'farmerId': await SessionManager.requireFarmerId(),
      'startYear': year,
      'endYear': year,
    });
    return TractorYearlyStats.fromJson(data['yearlyData'][0]);
  }
}
