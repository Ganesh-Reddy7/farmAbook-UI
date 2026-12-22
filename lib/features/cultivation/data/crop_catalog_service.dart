import 'package:farmabook/core/network/api_client.dart';

import '../models/crop_option.dart';

/// Crop catalog. Errors are thrown as ApiException.
class CropCatalogService {
  CropCatalogService({this.api = const ApiClient()});

  final ApiClient api;

  Future<List<CropCategory>> getCategories() async {
    final List data = await api.get('/cropMetaData/categories') ?? [];
    return data.map((e) => CropCategory.fromJson(e)).toList();
  }

  Future<List<CropOption>> getCrops(String categoryId) =>
      _crops({'categoryId': categoryId});

  Future<List<CropOption>> search(String text) => _crops({'search': text});

  Future<List<CropOption>> _crops(Map<String, dynamic> query) async {
    final List data = await api.get('/cropMetaData/crops', query: query) ?? [];
    return data.map((e) => CropOption.fromJson(e)).toList();
  }
}
