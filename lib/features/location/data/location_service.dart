import 'package:farmabook/core/network/api_client.dart';

import '../models/location_option.dart';

/// State, district, sub-district and village lists. These endpoints are public.
/// Errors are thrown as ApiException.
class LocationService {
  LocationService({this.api = const ApiClient()});

  final ApiClient api;

  Future<List<LocationOption>> fetchStates() => _list('states');

  Future<List<LocationOption>> fetchDistricts(String stateId) =>
      _list('districts', {'stateId': stateId});

  Future<List<LocationOption>> fetchSubDistricts(String districtId) =>
      _list('sub-districts', {'districtId': districtId});

  Future<List<LocationOption>> fetchVillages(String subDistrictId) =>
      _list('villages', {'subDistrictId': subDistrictId});

  Future<List<LocationOption>> _list(String level,
      [Map<String, dynamic>? query]) async {
    final List data = await api.get('/locations/$level',
            query: query, authenticated: false) ??
        [];
    return data.map((e) => LocationOption.fromJson(e)).toList();
  }
}
