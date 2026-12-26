import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/features/market/models/region.dart';
import 'package:farmabook/features/market/providers/market_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mandi_service.dart';
import '../models/mandi_price.dart';

final mandiServiceProvider = Provider((_) => const MandiService());

/// Null until the user chooses one, then it stays until the app is closed.
final chosenMandiRegionProvider = StateProvider<Region?>((_) => null);

/// The chosen region, or the user's own state.
final mandiRegionProvider = FutureProvider.autoDispose<Region>((ref) async {
  final chosen = ref.watch(chosenMandiRegionProvider);
  if (chosen != null) return chosen;
  try {
    final profile = await ref.watch(marketProfileProvider.future);
    return Region(state: profile.region.state);
  } catch (_) {
    return const Region();
  }
});

final mandiOverviewProvider =
    FutureProvider.autoDispose.family<MandiOverview, Region>((ref, region) {
  ref.watch(languageProvider);
  return ref.watch(mandiServiceProvider).getOverview(region);
});

final commodityProvider = FutureProvider.autoDispose
    .family<CommodityDetail, ({String id, Region region})>((ref, key) {
  ref.watch(languageProvider);
  return ref.watch(mandiServiceProvider).getCommodity(key.id, key.region);
});

typedef TrendKey = ({
  String id,
  Region region,
  String? marketId,
  TrendSpan span
});

final trendProvider = FutureProvider.autoDispose
    .family<List<DayPrice>, TrendKey>((ref, key) => ref
        .watch(mandiServiceProvider)
        .getTrend(key.id, key.region,
            marketId: key.marketId, days: key.span.days));
