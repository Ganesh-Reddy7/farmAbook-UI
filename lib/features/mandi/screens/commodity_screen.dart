import 'package:farmabook/core/l10n/texts.dart';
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
import '../widgets/crop_picture.dart';
import '../widgets/favorite_star.dart';
import '../widgets/price_change.dart';
import '../widgets/price_range.dart';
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
    await toggleFavorite(context, ref, commodity);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    // Another region has other markets
    ref.listen(mandiRegionProvider, (_, __) => _market = null);
    final region = ref.watch(mandiRegionProvider).valueOrNull ?? const Region();
    final provider = commodityProvider((id: widget.id, region: region));
    final detail = ref.watch(provider);
    return ProfilePage(
      title: detail.valueOrNull?.commodity.name ?? '',
      child: MarketAsync(
        value: detail,
        onRetry: () => ref.invalidate(provider),
        builder: (detail) => RefreshIndicator(
          onRefresh: () =>
              ref.refresh(provider.future).then<void>((_) {}, onError: (_) {}),
          child: _content(detail, region),
        ),
      ),
    );
  }

  Widget _content(CommodityDetail detail, Region region) {
    final texts = context.texts;
    final commodity = detail.commodity;
    final farmer =
        ref.watch(currentUserProvider).valueOrNull?.isFarmer ?? false;
    final header = [
      ChoiceTile(
        icon: Icons.place_outlined,
        text: regionLabel(texts, region),
        onTap: () => changeMandiRegion(context, ref, region),
      ),
      if (commodity.average != null) _summary(detail),
      MarketButton(
        label: commodity.followed ? texts.mandiUnfollow : texts.mandiFollow,
        icon: commodity.followed
            ? Icons.star_rounded
            : Icons.star_outline_rounded,
        onPressed: () => _follow(commodity),
      ),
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
                crop: CropOption(id: commodity.cropId!, name: commodity.name),
              ),
            );
          },
        ),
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
          : _MarketCard(
              price: detail.markets[index - header.length],
              best: detail.markets.first.modal,
              // Nothing to compare with a single one
              first: index == header.length && detail.markets.length > 1,
            ),
    );
  }

  Widget _summary(CommodityDetail detail) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final c = detail.commodity;
    final below = detail.belowSupport;
    return SurfaceCard(
      tint: colors.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CropPicture(c.englishName, size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      texts.mandiAverage,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      texts.perQuintalValue(formatMoney(c.average!)),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                    Text(
                      texts.mandiPerKg(formatMoney(c.average! / 100)),
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    PriceChange(c.change, percent: c.changePercent),
                  ],
                ),
              ),
            ],
          ),
          if (c.lowest != c.highest) ...[
            const SizedBox(height: 14),
            PriceRange(
              low: c.lowest!,
              price: c.average!,
              high: c.highest!,
              labels: true,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            [
              texts.mandiMarketsValue('${c.markets}'),
              texts.mandiUpdated(formatDate(c.lastDate!)),
            ].join(' · '),
            style: TextStyle(fontSize: 13, color: colors.secondaryText),
          ),
          if (detail.msp != null) ...[
            const SizedBox(height: 6),
            DetailRow(texts.mandiSupport, formatMoney(detail.msp!), bold: true),
          ],
          if (below != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    texts.mandiBelowSupport(formatMoney(below)),
                    style: const TextStyle(fontSize: 13, color: Colors.orange),
                  ),
                ),
              ],
            ),
        ],
      ),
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
    final markets = {
      for (final m in detail.markets) m.marketId: m,
    }.values.toList()
      ..sort((a, b) => a.market.compareTo(b.market));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(texts.mandiTrend),
        AppSelectField<MarketPrice>(
          label: texts.mandiAllMarkets,
          icon: Icons.storefront,
          items: markets,
          itemLabel: (m) => '${m.market}, ${m.district}',
          value: _market,
          onChanged: (market) => setState(() => _market = market),
          onClear: () => setState(() => _market = null),
        ),
        const SizedBox(height: 8),
        MarketChips<TrendSpan>(
          values: TrendSpan.values,
          label: (span) => span.label(texts),
          selected: _span,
          onSelected: (span) => setState(() => _span = span),
        ),
        const SizedBox(height: 8),
        SurfaceCard(
          child: MarketAsync(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            builder: (days) => days.length < 2
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      texts.mandiTrendFew,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.secondaryText,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      PriceTrendChart(days: days, msp: detail.msp),
                      const SizedBox(height: 10),
                      _TrendFigures(days),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Lowest and highest daily average of the shown time.
class _TrendFigures extends StatelessWidget {
  const _TrendFigures(this.days);

  final List<DayPrice> days;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final sorted = [...days]..sort((a, b) => a.average.compareTo(b.average));
    Widget figure(String label, DayPrice day) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: colors.secondaryText),
              ),
              Text(
                formatMoney(day.average),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),
              Text(
                formatDate(day.date),
                style: TextStyle(fontSize: 12, color: colors.secondaryText),
              ),
            ],
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        figure(texts.mandiLowest, sorted.first),
        const SizedBox(width: 12),
        figure(texts.mandiHighest, sorted.last),
      ],
    );
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({
    required this.price,
    required this.best,
    required this.first,
  });

  final MarketPrice price;

  /// The highest price of all markets.
  final double best;

  /// Whether this market pays it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final green = changeColor(context, 1);
    return SurfaceCard(
      tint: first ? green : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (first) ...[
            Row(
              children: [
                Icon(Icons.emoji_events_outlined, size: 18, color: green),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    context.texts.mandiBest,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      price.market,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(price.place, style: small),
                    if (price.kind.isNotEmpty) Text(price.kind, style: small),
                    Text(formatDate(price.date), style: small),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMoney(price.modal),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (price.low != price.high)
                      Text(
                        context.texts.mandiRange(
                          formatMoney(price.low),
                          formatMoney(price.high),
                        ),
                        textAlign: TextAlign.end,
                        style: small,
                      ),
                    const SizedBox(height: 2),
                    PriceChange(price.change, percent: price.changePercent),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // How the price compares to the best one
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: price.modal / best,
                minHeight: 5,
                color: first ? green : colors.accent.withValues(alpha: 0.6),
                backgroundColor: colors.border.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
