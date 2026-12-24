import 'package:farmabook/core/settings/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/crop_catalog_service.dart';
import '../data/crop_cycle_service.dart';
import '../models/crop_cycle.dart';

final cropCycleServiceProvider = Provider((ref) {
  ref.watch(languageProvider); // crop names
  return CropCycleService();
});

final cropCatalogServiceProvider = Provider((ref) {
  ref.watch(languageProvider); // crop names
  return CropCatalogService();
});

/// Crop cycles of one year (April to March).
final cropCyclesProvider = FutureProvider.autoDispose
    .family<List<CropCycle>, int>(
        (ref, year) => ref.watch(cropCycleServiceProvider).getForYear(year));
