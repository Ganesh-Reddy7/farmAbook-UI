import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/market/models/region.dart';
import 'package:farmabook/features/market/screens/edit_listing_screen.dart';
import 'package:farmabook/features/market/widgets/market_actions.dart';
import 'package:farmabook/features/market/widgets/market_widgets.dart';
import 'package:farmabook/features/market/widgets/region_fields.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mandi_price.dart';
import '../providers/mandi_providers.dart';
import '../widgets/price_change.dart';
import '../widgets/price_trend_chart.dart';
import 'mandi_screen.dart';

/// Prices of one crop: average, trend and every market of the region.
class CommodityScreen extends ConsumerStatefulWidget {
  const CommodityScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<CommodityScreen> createState() => _CommodityScreenState();
}

class _CommodityScreenState extends ConsumerState<CommodityScreen> {
  var _span = TrendSpan.month;

  /// The market the trend is shown for. Null for all of the region.
  MarketPrice? _market;
  bool _saving = false;

  Future<void> _follow(CommodityPrice commodity) async {
    if (_saving) return;
    setState(() => _saving = true);
    final service = ref.read(mandiServiceProvider);
    try {
      await (commodity.followed
          ? service.unfollow(commodity.id)
          : service.follow(commodity.id));
      ref.invalidate(commodityProvider);
      ref.invalidate(mandiOverviewProvider);
    } catch (e) {
      if (mounted) showMessage(context, apiErrorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Another region has other markets
    ref.listen(mandiRegionProvider, (_, __) => _market = null);
    final region =
        ref.watch(mandiRegionProvider).valueOrNull ?? const Region();
    final provider = commodityProvider((id: widget.id, region: region));
    final detail = ref.watch(provider);
    return ProfilePage(
      title: detail.valueOrNull?.commodity.name ?? '',
      child: MarketAsync(
        value: detail,
        onRetry: () => ref.invalidate(provider),
        builder: (detail) => RefreshIndicator(
          onRefresh: () => ref
              .refresh(provider.future)
              .then<void>((_) {}, onError: (_) {}),
          child: _content(detail, region),
        ),
      ),
    );
  }

  Widget _content(CommodityDetail detail, Region region) {
    final texts = context.texts;
    final commodity = detail.commodity;
    final farmer = ref.watch(currentUserProvider).valueOrNull?.isFarmer ?? false;
    final header = [
      ChoiceTile(
          icon: Icons.place_outlined,
          text: regionLabel(texts, region),
          onTap: () => changeMandiRegion(context, ref, region)),
      if (commodity.average != null) _summary(detail),
      MarketButton(
          label: commodity.followed ? texts.mandiUnfollow : texts.mandiFollow,
          icon: commodity.followed
              ? Icons.star_rounded
              : Icons.star_outline_rounded,
          onPressed: () => _follow(commodity)),
      if (farmer && commodity.cropId != null) ...[
        const SizedBox(height: 8),
        MarketButton(
            label: texts.mandiSell,
            icon: Icons.storefront,
            primary: true,
            onPressed: () async {
              await openMarketPage(
                  context,
                  EditListingScreen(
                      crop: CropOption(
                          id: commodity.cropId!, name: commodity.name)));
            }),
      ],
      if (detail.markets.isEmpty)
        StateMessage(icon: Icons.currency_rupee, message: texts.mandiNoneHere)
      else ...[
        _trend(detail, region),
        SectionTitle(texts.mandiMarkets),
      ],
    ];
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: header.length + detail.markets.length,
      itemBuilder: (_, index) => index < header.length
          ? header[index]
          : _MarketCard(price: detail.markets[index - header.length]),
    );
  }

  Widget _summary(CommodityDetail detail) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final c = detail.commodity;
    final below = detail.belowSupport;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(texts.mandiAverage,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        const SizedBox(height: 2),
        Text(texts.perQuintalValue(formatMoney(c.average!)),
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colors.primaryText)),
        const SizedBox(height: 4),
        PriceChange(c.change),
        const SizedBox(height: 4),
        Text(
            [
              texts.mandiRange(formatMoney(c.lowest!), formatMoney(c.highest!)),
              texts.mandiMarketsValue('${c.markets}'),
              texts.mandiUpdated(formatDate(c.lastDate!)),
            ].join(' · '),
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        if (detail.msp != null) ...[
          const SizedBox(height: 6),
          DetailRow(texts.mandiSupport, formatMoney(detail.msp!), bold: true),
        ],
        if (below != null)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, size: 16, color: Colors.orange),
            const SizedBox(width: 6),
            Expanded(
              child: Text(texts.mandiBelowSupport(formatMoney(below)),
                  style: const TextStyle(fontSize: 13, color: Colors.orange)),
            ),
          ]),
      ]),
    );
  }

  Widget _trend(CommodityDetail detail, Region region) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final provider = trendProvider((
      id: widget.id,
      region: region,
      marketId: _market?.marketId,
      span: _span,
    ));
    // One entry per market, although it can report several varieties
    final markets = {for (final m in detail.markets) m.marketId: m}
        .values
        .toList()
      ..sort((a, b) => a.market.compareTo(b.market));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(texts.mandiTrend),
      AppSelectField<MarketPrice>(
          label: texts.mandiAllMarkets,
          icon: Icons.storefront,
          items: markets,
          itemLabel: (m) => '${m.market}, ${m.district}',
          value: _market,
          onChanged: (market) => setState(() => _market = market),
          onClear: () => setState(() => _market = null)),
      const SizedBox(height: 8),
      MarketChips<TrendSpan>(
          values: TrendSpan.values,
          label: (span) => span.label(texts),
          selected: _span,
          onSelected: (span) => setState(() => _span = span)),
      const SizedBox(height: 8),
      SurfaceCard(
        child: MarketAsync(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (days) => days.length < 2
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(texts.mandiTrendFew,
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 14, color: colors.secondaryText)),
                )
              : PriceTrendChart(days: days, msp: detail.msp),
        ),
      ),
    ]);
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({required this.price});

  final MarketPrice price;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    return SurfaceCard(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(price.market,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
            const SizedBox(height: 2),
            Text(price.place, style: small),
            if (price.kind.isNotEmpty) Text(price.kind, style: small),
            Text(formatDate(price.date), style: small),
          ]),
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 130),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatMoney(price.modal),
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText)),
            const SizedBox(height: 2),
            if (price.low != price.high)
              Text(
                  context.texts.mandiRange(
                      formatMoney(price.low), formatMoney(price.high)),
                  textAlign: TextAlign.end,
                  style: small),
            const SizedBox(height: 2),
            PriceChange(price.change),
          ]),
        ),
      ]),
    );
  }
}
