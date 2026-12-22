import 'package:farmabook/core/network/api_client.dart';

import '../models/parcel.dart';

/// The backend finds the farmer from the login token. Errors are thrown as
/// ApiException.
class ParcelService {
  ParcelService({this.api = const ApiClient()});

  final ApiClient api;

  Future<List<Parcel>> getParcels() async {
    final List data = await api.get('/parcels/getParcels') ?? [];
    return data.map((e) => Parcel.fromJson(e)).toList();
  }

  /// Units the backend can convert to acres in this state.
  Future<List<AreaUnit>> getAreaUnits(String stateCode) async {
    final List codes = await api
            .get('/parcels/area-units', query: {'stateCode': stateCode}) ??
        [];
    return AreaUnit.values.where((unit) => codes.contains(unit.code)).toList();
  }

  Future<Parcel> addParcel({
    required String villageId,
    required double area,
    required AreaUnit unit,
    String? surveyNumber,
    OwnershipType? ownership,
  }) async {
    final data = await api.post('/parcels/createParcel', body: {
      'villageId': villageId,
      'area': area,
      'areaUnit': unit.code,
      if (surveyNumber != null && surveyNumber.isNotEmpty)
        'surveyNumber': surveyNumber,
      if (ownership != null) 'ownershipType': ownership.code,
    });
    return Parcel.fromJson(data);
  }

  Future<void> deleteParcel(String parcelId) =>
      api.delete('/parcels/parcels/$parcelId');
}
