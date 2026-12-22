import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/utils/formatters.dart';

import '../models/crop_return.dart';

/// The backend finds the farmer from the login token. Errors are thrown as
/// ApiException.
class CropReturnService {
  CropReturnService({this.api = const ApiClient()});

  final ApiClient api;

  Future<List<CropReturn>> getForYear(int year) async {
    final List data = await api.get('/crop-returns/financial-year/$year') ?? [];
    return data.map((e) => CropReturn.fromJson(e)).toList();
  }

  Future<void> add({
    required String cycleId,
    required DateTime date,
    required double amount,
    double? quantity,
    String? description,
  }) =>
      api.post('/crop-returns', body: {
        'cycleId': cycleId,
        'date': apiDate(date),
        'amount': amount,
        if (quantity != null) 'quantity': quantity,
        if (description != null && description.isNotEmpty)
          'description': description,
      });

  Future<void> delete(String returnId) => api.delete('/crop-returns/$returnId');
}
