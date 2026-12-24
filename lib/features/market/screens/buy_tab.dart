import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/cultivation/screens/select_crop_screen.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../models/market_enums.dart';
import '../models/region.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import '../widgets/paged_list.dart';
import '../widgets/region_fields.dart';
import 'bulk_order_screen.dart';
import 'listing_screen.dart';

/// What others have on sale: first per crop, then the farmers of one crop.
class BuyTab extends ConsumerStatefulWidget {
  const BuyTab({super.key});

  @override
  ConsumerState<BuyTab> createState() => _BuyTabState();
}

class _BuyTabState extends ConsumerState<BuyTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _startInOwnState();
  }

  /// Nearby crops first, unless the user already chose a region.
  Future<void> _startInOwnState() async {
    try {
      final profile = await ref.read(marketProfileProvider.future);
      final own = profile.region.state;
      if (!mounted || own == null) return;
      final filter = ref.read(marketFilterProvider);
      if (filter.region == const Region()) {
        _set(filter.withRegion(Region(state: own)));
      }
    } catch (_) {
      // All of India is fine too
    }
  }

  void _set(MarketFilter filter) =>
      ref.read(marketFilterProvider.notifier).state = filter;

  Future<void> _chooseCrop() async {
    final crop =
        await openMarketPage<CropOption>(context, const SelectCropScreen());
    if (crop != null && mounted) {
      _set(ref.read(marketFilterProvider).withCrop(crop));
    }
  }

  Future<void> _chooseRegion() async {
    var region = ref.read(marketFilterProvider).region;
    final chosen = await showMarketSheet<Region>(
      context,
      context.texts.marketChooseRegion,
      (sheet) => StatefulBuilder(
        builder: (context, setSheet) => Column(children: [
          RegionFields(
              region: region,
              onChanged: (value) => setSheet(() => region = value)),
          const SizedBox(height: 18),
          AppSaveButton(
              label: regionLabel(context.texts, region),
              saving: false,
              onPressed: () => Navigator.pop(sheet, region)),
        ]),
      ),
    );
    if (chosen != null && mounted) {
      _set(ref.read(marketFilterProvider).withRegion(chosen));
    }
  }

  Future<void> _chooseSort() async {
    final colors = appColorsOf(context);
    final filter = ref.read(marketFilterProvider);
    final sort = await CommonBottomSheetSelector.show<ListingSort>(
      context: context,
      title: context.texts.sortBy,
      items: ListingSort.values,
      displayText: (sort) => sort.label(context.texts),
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: filter.sort,
    );
    if (sort != null && mounted) _set(filter.withSort(sort));
  }

  Future<void> _chooseQuality() async {
    final filter = ref.read(marketFilterProvider);
    var (grade, organic, inspected) =
        (filter.minGrade, filter.organic, filter.inspected);
    final apply = await showMarketSheet<bool>(
      context,
      context.texts.marketFilters,
      (sheet) => StatefulBuilder(builder: (context, setSheet) {
        final colors = appColorsOf(context);
        Widget option(String text, bool value, ValueChanged<bool> onChanged) =>
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(text,
                  style: TextStyle(fontSize: 15, color: colors.primaryText)),
              activeThumbColor: colors.accent,
              value: value,
              onChanged: (on) => setSheet(() => onChanged(on)),
            );
        return Column(children: [
          AppSelectField<QualityGrade>(
            label: context.texts.marketMinGrade,
            icon: Icons.workspace_premium_outlined,
            items: QualityGrade.values,
            itemLabel: (grade) => grade.label(context.texts),
            value: grade,
            onChanged: (picked) => setSheet(() => grade = picked),
            onClear: () => setSheet(() => grade = null),
          ),
          option(context.texts.marketOrganicOnly, organic, (on) => organic = on),
          option(context.texts.marketInspectedOnly, inspected,
              (on) => inspected = on),
          const SizedBox(height: 10),
          AppSaveButton(
              label: context.texts.marketApply,
              saving: false,
              onPressed: () => Navigator.pop(sheet, true)),
        ]);
      }),
    );
    if (apply == true && mounted) {
      _set(filter.withQuality(
          minGrade: grade, organic: organic, inspected: inspected));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final filter = ref.watch(marketFilterProvider);
    final header = [
      _Choice(
          icon: Icons.place_outlined,
          text: regionLabel(context.texts, filter.region),
          onTap: _chooseRegion),
      _Choice(
          icon: Icons.grass,
          text: filter.crop?.name ?? context.texts.marketAllCrops,
          onTap: _chooseCrop,
          onClear: filter.crop == null
              ? null
              : () => _set(filter.withCrop(null))),
      const SizedBox(height: 4),
      MarketButton(
        label: context.texts.marketBulkBuy,
        icon: Icons.local_shipping_outlined,
        onPressed: () async {
          await openMarketPage(context,
              BulkOrderScreen(crop: filter.crop, region: filter.region));
        },
      ),
    ];
    return filter.crop == null
        ? _crops(filter, header)
        : _listings(filter, header);
  }

  Widget _crops(MarketFilter filter, List<Widget> header) {
    final crops = ref.watch(availabilityProvider(filter.region));
    return RefreshIndicator(
      onRefresh: () => ref
          .refresh(availabilityProvider(filter.region).future)
          .then<void>((_) {}, onError: (_) {}),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ...header,
          SectionTitle(context.texts.marketCropsOnSale),
          MarketAsync(
            value: crops,
            onRetry: () => ref.invalidate(availabilityProvider(filter.region)),
            builder: (crops) => crops.isEmpty
                ? StateMessage(
                    icon: Icons.storefront,
                    message: context.texts.marketNothingOnSale)
                : Column(children: [
                    for (final crop in crops)
                      _CropCard(
                          crop: crop,
                          onTap: () => _set(filter.withCrop(CropOption(
                              id: crop.cropId, name: crop.cropName)))),
                  ]),
          ),
        ],
      ),
    );
  }

  Widget _listings(MarketFilter filter, List<Widget> header) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return PagedList<Listing>(
      query: filter,
      load: (page) =>
          ref.read(marketServiceProvider).search(filter.toQuery(), page),
      emptyIcon: Icons.search_off,
      emptyMessage: texts.marketNothingOnSale,
      header: [
        ...header,
        Row(children: [
          Expanded(
            child: TextButton.icon(
              onPressed: _chooseSort,
              icon: const Icon(Icons.sort, size: 18),
              label: Text(filter.sort.label(texts),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              style: TextButton.styleFrom(foregroundColor: colors.primaryText),
            ),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: _chooseQuality,
              icon: const Icon(Icons.tune, size: 18),
              label: Text(
                  filter.count == 0
                      ? texts.marketFilters
                      : '${texts.marketFilters} (${filter.count})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              style: TextButton.styleFrom(
                  foregroundColor:
                      filter.count == 0 ? colors.primaryText : colors.accent),
            ),
          ),
        ]),
        const SizedBox(height: 4),
      ],
      itemBuilder: (listing) => ListingCard(
          listing: listing,
          onTap: () => openMarketPage(context, ListingScreen(id: listing.id))),
    );
  }
}

/// A chosen value that opens its selection.
class _Choice extends StatelessWidget {
  const _Choice(
      {required this.icon, required this.text, required this.onTap, this.onClear});

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SurfaceCard(
      gap: 8,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(children: [
          const SizedBox(width: 12),
          Icon(icon, size: 20, color: colors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, color: colors.primaryText)),
          ),
          if (onClear == null)
            Icon(Icons.keyboard_arrow_down, color: colors.secondaryText)
          else
            IconButton(
                tooltip: context.texts.clear,
                icon: Icon(Icons.close, size: 18, color: colors.secondaryText),
                onPressed: onClear),
          if (onClear == null) const SizedBox(width: 12),
        ]),
      ),
    );
  }
}

class _CropCard extends StatelessWidget {
  const _CropCard({required this.crop, required this.onTap});

  final CropAvailability crop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    return SurfaceCard(
      onTap: onTap,
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(crop.cropName,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
            const SizedBox(height: 3),
            Text(
                crop.lowest == crop.highest
                    ? texts.perQuintalValue(formatMoney(crop.lowest))
                    : texts.marketPriceRange(
                        formatMoney(crop.lowest), formatMoney(crop.highest)),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.green)),
            const SizedBox(height: 3),
            Text(
                '${texts.quintalsValue(formatNumber(crop.quantity))} · '
                '${texts.marketFarmersValue('${crop.farmers}')}'
                '${crop.lowest == crop.highest ? '' : ' · ${texts.marketAverageValue(formatMoney(crop.average))}'}',
                style: small),
          ]),
        ),
        Icon(Icons.chevron_right, color: colors.secondaryText),
      ]),
    );
  }
}
