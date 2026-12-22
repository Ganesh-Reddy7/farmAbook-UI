import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/crop_cycle.dart';

/// The backend finds the farmer from the login token. Errors are thrown as
/// ApiException.
class CropCycleService {
  CropCycleService({this.api = const ApiClient()});

  static const _base = '/parcelCropCycle';

  final ApiClient api;

  Future<List<CropCycle>> getForYear(int year) =>
      _list('$_base/farmer/crop-cycles', {'year': year});

  Future<List<CropCycle>> getForParcel(String parcelId) =>
      _list('$_base/parcels/$parcelId/crop-cycles');

  Future<AreaAvailability> getAvailability(
      String parcelId, int year, Season season) async {
    final data = await api.get('$_base/parcels/$parcelId/available-area',
        query: {'year': year, 'season': season.code});
    return AreaAvailability.fromJson(data);
  }

  /// Saving a crop that is already recorded for the same parcel, year and
  /// season replaces its area and dates.
  Future<CropCycle> save({
    required String parcelId,
    required String cropId,
    required int year,
    required Season season,
    required double area,
    DateTime? sowingDate,
    DateTime? expectedHarvestDate,
  }) async {
    final data = await api.post('$_base/parcels/$parcelId/crop-cycles', body: {
      'cropId': cropId,
      'year': year,
      'season': season.code,
      'area': area,
      if (sowingDate != null) 'sowingDate': apiDate(sowingDate),
      if (expectedHarvestDate != null)
        'expectedHarvestDate': apiDate(expectedHarvestDate),
    });
    return CropCycle.fromJson(data);
  }

  Future<void> delete(String cycleId) =>
      api.delete('$_base/crop-cycles/$cycleId');

  Future<List<CropCycle>> _list(String path,
      [Map<String, dynamic>? query]) async {
    final List data = await api.get(path, query: query) ?? [];
    return data.map((e) => CropCycle.fromJson(e)).toList();
  }
}
