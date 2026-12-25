import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/features/market/models/region.dart';

import '../models/mandi_price.dart';

/// Daily prices of the agricultural markets. Errors are thrown as ApiException.
class MandiService {
  const MandiService({this.api = const ApiClient()});

  final ApiClient api;

  Future<MandiOverview> getOverview(Region region) async =>
      MandiOverview.fromJson(
          await api.get('/mandi/overview', query: region.toQuery()));

  Future<CommodityDetail> getCommodity(String id, Region region) async =>
      CommodityDetail.fromJson(
          await api.get('/mandi/commodities/$id', query: region.toQuery()));

  Future<List<DayPrice>> getTrend(String id, Region region,
      {String? marketId, required int days}) async {
    final json = await api.get('/mandi/commodities/$id/trend', query: {
      ...region.toQuery(),
      if (marketId != null) 'marketId': marketId,
      'days': days,
    });
    return [for (final e in json as List) DayPrice.fromJson(e)];
  }

  Future<void> follow(String id) => api.put('/mandi/commodities/$id/follow');

  Future<void> unfollow(String id) =>
      api.delete('/mandi/commodities/$id/follow');
}
