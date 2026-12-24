import 'package:farmabook/core/l10n/texts.dart';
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

  Future<List<CropOption>> search(String text) async {
    // The backend searches the English names only
    if (!RegExp('[^\\x00-\\x7F]').hasMatch(text)) {
      return _crops({'search': text});
    }
    final all = await (_all ??= _loadAll());
    return all.where((crop) => crop.name.contains(text.trim())).toList();
  }

  Future<List<CropOption>>? _all;

  Future<List<CropOption>> _loadAll() async {
    try {
      final categories = await getCategories();
      final crops =
          await Future.wait([for (final c in categories) getCrops(c.id)]);
      return crops.expand((list) => list).toList();
    } catch (_) {
      _all = null; // the next search tries again
      rethrow;
    }
  }

  /// States whose crop names are in the language of the app.
  static const _stateCodes = {'te': '36', 'hi': '7'};

  Future<List<CropOption>> _crops(Map<String, dynamic> query) async {
    final stateCode = _stateCodes[appTexts.localeName];
    final List data = await api.get('/cropMetaData/crops', query: {
          ...query,
          if (stateCode != null) 'stateCode': stateCode,
        }) ??
        [];
    return data.map((e) => CropOption.fromJson(e)).toList();
  }
}
