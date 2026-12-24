import 'dart:async';
import 'dart:typed_data';

import 'package:farmabook/core/network/json_enum.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/location/data/location_service.dart';
import 'package:farmabook/features/location/models/location_option.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/market_admin_service.dart';
import '../data/market_service.dart';
import '../models/listing.dart';
import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../models/market_profile.dart';
import '../models/region.dart';

final marketServiceProvider = Provider((_) => const MarketService());
final marketAdminServiceProvider = Provider((_) => const MarketAdminService());

/// Counts the changes the user made. Everything loaded from the market watches
/// it, so one call of [refreshMarket] updates every open screen.
final marketVersionProvider = StateProvider<int>((_) => 0);

void refreshMarket(WidgetRef ref) =>
    ref.read(marketVersionProvider.notifier).state++;

/// How many changes are on their way to the backend.
final marketSendingProvider = StateProvider<int>((_) => 0);

/// Loads again after a change and in another language.
void _watchChanges(Ref ref) {
  ref.watch(marketVersionProvider);
  ref.watch(languageProvider);
}

final marketSummaryProvider = FutureProvider.autoDispose<MarketSummary>((ref) {
  _watchChanges(ref);
  return ref.watch(marketServiceProvider).getSummary();
});

final marketProfileProvider = FutureProvider.autoDispose<MarketProfile>((ref) {
  _watchChanges(ref);
  return ref.watch(marketServiceProvider).getProfile();
});

final availabilityProvider = FutureProvider.autoDispose
    .family<List<CropAvailability>, Region>((ref, region) {
  _watchChanges(ref);
  return ref.watch(marketServiceProvider).getAvailability(region);
});

final listingProvider =
    FutureProvider.autoDispose.family<ListingDetail, String>((ref, id) {
  _watchChanges(ref);
  return ref.watch(marketServiceProvider).getListing(id);
});

final orderProvider = FutureProvider.autoDispose
    .family<OrderDetail, ({String id, bool admin})>((ref, key) {
  _watchChanges(ref);
  return key.admin
      ? ref.watch(marketAdminServiceProvider).getOrder(key.id)
      : ref.watch(marketServiceProvider).getOrder(key.id);
});

typedef CropInState = ({String cropId, String? stateId});

final priceSuggestionProvider = FutureProvider.autoDispose
    .family<PriceSuggestion, CropInState>((ref, key) => ref
        .watch(marketServiceProvider)
        .suggestPrice(key.cropId, stateId: key.stateId));

/// Photos never change, so they are kept a while for scrolling back.
final marketFileProvider =
    FutureProvider.autoDispose.family<Uint8List, String>((ref, id) async {
  final file = await ref.watch(marketServiceProvider).getFile(id);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), link.close);
  ref.onDispose(timer.cancel);
  return file;
});

final statesProvider = FutureProvider.autoDispose<List<LocationOption>>(
    (_) => LocationService().fetchStates());

final districtsProvider = FutureProvider.autoDispose
    .family<List<LocationOption>, String>(
        (_, stateId) => LocationService().fetchDistricts(stateId));

/// What the buyer is looking for.
class MarketFilter {
  const MarketFilter({
    this.region = const Region(),
    this.crop,
    this.minGrade,
    this.organic = false,
    this.inspected = false,
    this.sort = ListingSort.newest,
  });

  final Region region;

  /// Null shows what is on sale per crop.
  final CropOption? crop;
  final QualityGrade? minGrade;
  final bool organic;
  final bool inspected;
  final ListingSort sort;

  /// How many of the filters in the filter sheet are on.
  int get count =>
      [minGrade != null, organic, inspected].where((on) => on).length;

  MarketFilter withRegion(Region region) => _with(region: region);

  MarketFilter withCrop(CropOption? crop) => MarketFilter(
      region: region,
      crop: crop,
      minGrade: minGrade,
      organic: organic,
      inspected: inspected,
      sort: sort);

  MarketFilter withSort(ListingSort sort) => _with(sort: sort);

  MarketFilter withQuality(
          {QualityGrade? minGrade,
          required bool organic,
          required bool inspected}) =>
      MarketFilter(
          region: region,
          crop: crop,
          minGrade: minGrade,
          organic: organic,
          inspected: inspected,
          sort: sort);

  MarketFilter _with({Region? region, ListingSort? sort}) => MarketFilter(
      region: region ?? this.region,
      crop: crop,
      minGrade: minGrade,
      organic: organic,
      inspected: inspected,
      sort: sort ?? this.sort);

  Map<String, dynamic> toQuery() => {
        ...region.toQuery(),
        if (crop != null) 'cropId': crop!.id,
        if (minGrade != null) 'minGrade': minGrade!.json,
        if (organic) 'organic': true,
        if (inspected) 'inspected': true,
        'sort': sort.json,
      };
}

final marketFilterProvider =
    StateProvider.autoDispose<MarketFilter>((_) => const MarketFilter());
