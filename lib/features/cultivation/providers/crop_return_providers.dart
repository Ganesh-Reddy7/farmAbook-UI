import 'package:farmabook/core/settings/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/crop_return_service.dart';
import '../models/crop_return.dart';

final cropReturnServiceProvider = Provider((ref) {
  ref.watch(languageProvider); // crop names
  return CropReturnService();
});

/// Returns dated in one year (April to March).
final cropReturnsProvider = FutureProvider.autoDispose
    .family<List<CropReturn>, int>(
        (ref, year) => ref.watch(cropReturnServiceProvider).getForYear(year));
