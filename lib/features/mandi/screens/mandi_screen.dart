import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/providers/crop_cycle_providers.dart';
import 'package:farmabook/features/cultivation/screens/add_crop_cycle_screen.dart';
import 'package:farmabook/features/market/models/region.dart';
import 'package:farmabook/features/market/widgets/market_actions.dart';
import 'package:farmabook/features/market/widgets/market_widgets.dart';
import 'package:farmabook/features/market/widgets/region_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mandi_price.dart';
import '../providers/mandi_providers.dart';
import '../widgets/commodity_card.dart';
import '../widgets/favorite_star.dart';
import '../widgets/price_movers.dart';
import 'commodity_screen.dart';

/// Asks for another region and keeps it for the whole tab.
Future<void> changeMandiRegion(
    BuildContext context, WidgetRef ref, Region region) async {
  final chosen = await chooseRegion(context, region);
  if (chosen != null && context.mounted) {
    ref.read(chosenMandiRegionProvider.notifier).state = chosen;
  }
}

enum _Filter { every, rising, falling }

/// The Mandi tab: today's prices in the markets of a region, for all crops,
/// the favorites and the crops sown this year.
class MandiScreen extends ConsumerStatefulWidget {
  const MandiScreen({super.key});

  @override
  ConsumerState<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends ConsumerState<MandiScreen>
    with SingleTickerProviderStateMixin {
  final _search = TextEditingController();
  var _filter = _Filter.every;

  /// Only farmers sow crops.
  late final bool _farmer =
      ref.read(currentUserProvider).valueOrNull?.isFarmer ?? false;
  late final _tabs = TabController(length: _farmer ? 3 : 2, vsync: this);

  /// April to March, as on the dashboard.
  final _year = financialYearOf(DateTime.now());

  @override
  void dispose() {
    _search.dispose();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final region = ref.watch(mandiRegionProvider).valueOrNull;
    if (region == null) {
      return ColoredBox(
          color: colors.card,
          child: const Center(child: CircularProgressIndicator()));
    }
    final overview = ref.watch(mandiOverviewProvider(region));
    return ColoredBox(
      color: colors.card,
      child: Column(children: [
        TabBar(
          controller: _tabs,
          labelColor: colors.accent,
          unselectedLabelColor: colors.secondaryText,
          indicatorColor: colors.accent,
          dividerColor: colors.border,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          tabs: [
            Tab(text: texts.mandiAll),
            Tab(text: texts.mandiFollowed),
            if (_farmer) Tab(text: texts.mandiMine),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ChoiceTile(
              icon: Icons.place_outlined,
              text: regionLabel(texts, region),
              onTap: () => changeMandiRegion(context, ref, region)),
        ),
        Expanded(
          child: TabBarView(controller: _tabs, children: [
            _list('all', region, overview, _all),
            _list('favorites', region, overview, _favorites),
            if (_farmer) _list('mine', region, overview, _mine),
          ]),
        ),
      ]),
    );
  }

  /// One section. [rows] is only asked once there are prices.
  Widget _list(String key, Region region, AsyncValue<MandiOverview> overview,
      List<Widget Function()> Function(MandiOverview) rows) {
    final texts = context.texts;
    final provider = mandiOverviewProvider(region);
    final loaded = overview.valueOrNull;
    final updatedOn = loaded?.updatedOn;
    final items = [
      if (loaded != null && updatedOn != null)
        ...rows(loaded)
      else
        () => MarketAsync(
              value: overview,
              onRetry: () => ref.invalidate(provider),
              builder: (_) => StateMessage(
                  icon: Icons.currency_rupee, message: texts.mandiNoPrices),
            ),
    ];
    return RefreshIndicator(
      onRefresh: () {
        ref.invalidate(cropCyclesProvider(_year));
        return ref.refresh(provider.future).then<void>((_) {}, onError: (_) {});
      },
      child: ListView.builder(
        key: PageStorageKey('mandi-$key'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        itemBuilder: (_, index) => items[index](),
      ),
    );
  }

  List<Widget Function()> _all(MandiOverview overview) {
    final texts = context.texts;
    if (overview.commodities.isEmpty) {
      return [
        () => StateMessage(
            icon: Icons.currency_rupee, message: texts.mandiNoneHere)
      ];
    }
    final search = _search.text;
    // The backend sends the favorites first, but they have their own section
    final matching = [
      for (final c in overview.commodities)
        if (c.matches(search)) c
    ]..sort((a, b) => a.markets == b.markets
        ? a.name.compareTo(b.name)
        : b.markets.compareTo(a.markets));
    final byFilter = {
      _Filter.every: matching,
      _Filter.rising: matching.where((c) => c.rising).toList(),
      _Filter.falling: matching.where((c) => c.falling).toList(),
    };
    final filters =
        _Filter.values.where((f) => byFilter[f]!.isNotEmpty).toList();
    // Another region or search can have none of the chosen kind
    final filter = filters.contains(_filter) ? _filter : _Filter.every;
    final found = byFilter[filter]!;
    final movers = search.isEmpty && filter == _Filter.every
        ? overview.movers
        : const <CommodityPrice>[];
    return [
      () => AppTextField(
          label: texts.mandiSearch,
          icon: Icons.search,
          controller: _search,
          onChanged: (_) => setState(() {})),
      () => _UpdatedOn(overview.updatedOn!),
      if (movers.length > 1) ...[
        () => SectionTitle(texts.mandiMovers),
        () => PriceMovers(movers, onTap: _open),
      ],
      if (filters.length > 1)
        () => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MarketChips<_Filter>(
                  values: filters,
                  label: (f) {
                    final count = '${byFilter[f]!.length}';
                    return switch (f) {
                      _Filter.every => texts.mandiEvery(count),
                      _Filter.rising => texts.mandiRising(count),
                      _Filter.falling => texts.mandiFalling(count),
                    };
                  },
                  selected: filter,
                  onSelected: (f) => setState(() => _filter = f)),
            ),
      () => const SizedBox(height: 10),
      for (final c in found) () => _card(c),
      if (found.isEmpty)
        () =>
            StateMessage(icon: Icons.search_off, message: texts.mandiNotFound),
      () => const _Source(),
    ];
  }

  List<Widget Function()> _favorites(MandiOverview overview) {
    final favorites = overview.commodities.where((c) => c.followed).toList();
    if (favorites.isEmpty && overview.followedWithoutPrice.isEmpty) {
      return [
        () => StateMessage(
            icon: Icons.star_outline_rounded,
            message: context.texts.mandiFollowHint)
      ];
    }
    return [
      () => _UpdatedOn(overview.updatedOn!),
      () => const SizedBox(height: 10),
      for (final c in favorites) () => _card(c),
      for (final c in overview.followedWithoutPrice)
        () => NoPriceCard(
            key: ValueKey(c.id),
            name: c.name,
            englishName: c.englishName,
            star: FavoriteStar(c),
            onTap: () => _open(c)),
      () => const _Source(),
    ];
  }

  List<Widget Function()> _mine(MandiOverview overview) {
    final texts = context.texts;
    final year = financialYearLabel(_year);
    final cycles = ref.watch(cropCyclesProvider(_year));
    final sown = cycles.valueOrNull;
    if (sown == null) {
      return [
        () => MarketAsync(
            value: cycles,
            onRetry: () => ref.invalidate(cropCyclesProvider(_year)),
            builder: (_) => const SizedBox())
      ];
    }
    Future<void> add() =>
        openMarketPage(context, AddCropCycleScreen(year: _year));
    if (sown.isEmpty) {
      return [
        () => StateMessage(
            icon: Icons.grass,
            message: texts.mandiNoneSown(year),
            actionLabel: texts.addCrop,
            onAction: add)
      ];
    }
    // A crop can be sown on several parcels, and have several prices
    final prices = <CommodityPrice>{};
    final without = <String>{};
    for (final cycle in sown) {
      final found = overview.commodities
          .where((c) => c.farmCropIds.contains(cycle.cropId));
      found.isEmpty ? without.add(cycle.cropName) : prices.addAll(found);
    }
    return [
      () => Row(children: [
            Expanded(child: SectionTitle(texts.mandiSown(year))),
            TextButton.icon(
                onPressed: add,
                style: TextButton.styleFrom(
                    foregroundColor: appColorsOf(context).accent),
                icon: const Icon(Icons.add, size: 18),
                label: Text(texts.addCrop)),
          ]),
      for (final c in prices) () => _card(c),
      for (final name in without)
        () => NoPriceCard(name: name, englishName: name),
      () => _UpdatedOn(overview.updatedOn!),
      () => const _Source(),
    ];
  }

  Widget _card(CommodityPrice commodity) => CommodityCard(
      key: ValueKey(commodity.id),
      commodity: commodity,
      onTap: () => _open(commodity));

  void _open(CommodityPrice commodity) =>
      openMarketPage(context, CommodityScreen(id: commodity.id));
}

class _UpdatedOn extends StatelessWidget {
  const _UpdatedOn(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
            '${context.texts.mandiUpdated(formatDate(day))} · ${context.texts.mandiPerQuintal}',
            style: TextStyle(
                fontSize: 13, color: appColorsOf(context).secondaryText)),
      );
}

class _Source extends StatelessWidget {
  const _Source();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(context.texts.mandiSource,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12, color: appColorsOf(context).secondaryText)),
      );
}
