import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/market/models/region.dart';
import 'package:farmabook/features/market/widgets/market_actions.dart';
import 'package:farmabook/features/market/widgets/market_widgets.dart';
import 'package:farmabook/features/market/widgets/region_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mandi_price.dart';
import '../providers/mandi_providers.dart';
import '../widgets/price_change.dart';
import 'commodity_screen.dart';

/// Asks for another region and keeps it for the whole tab.
Future<void> changeMandiRegion(
    BuildContext context, WidgetRef ref, Region region) async {
  final chosen = await chooseRegion(context, region);
  if (chosen != null && context.mounted) {
    ref.read(chosenMandiRegionProvider.notifier).state = chosen;
  }
}

/// The Mandi tab: today's prices in the markets of a region.
class MandiScreen extends ConsumerStatefulWidget {
  const MandiScreen({super.key});

  @override
  ConsumerState<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends ConsumerState<MandiScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final region = ref.watch(mandiRegionProvider).valueOrNull;
    return ColoredBox(
      color: appColorsOf(context).card,
      child: region == null
          ? const Center(child: CircularProgressIndicator())
          : _prices(region),
    );
  }

  Widget _prices(Region region) {
    final texts = context.texts;
    final provider = mandiOverviewProvider(region);
    final overview = ref.watch(provider);
    final loaded = overview.valueOrNull;
    final updatedOn = loaded?.updatedOn;
    final search = _search.text;
    final found = [
      for (final c in loaded?.commodities ?? const <CommodityPrice>[])
        if (c.matches(search)) c
    ];
    final mine = found.where((c) => c.followed).toList();
    final others = found.where((c) => !c.followed).toList();
    final rows = <Widget Function()>[
      () => ChoiceTile(
          icon: Icons.place_outlined,
          text: regionLabel(texts, region),
          onTap: () => changeMandiRegion(context, ref, region)),
      if (loaded != null && loaded.commodities.isNotEmpty) ...[
        () => AppTextField(
            label: texts.mandiSearch,
            icon: Icons.search,
            controller: _search,
            onChanged: (_) => setState(() {})),
        () => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  '${texts.mandiUpdated(formatDate(updatedOn!))} · ${texts.mandiPerQuintal}',
                  style: TextStyle(
                      fontSize: 13, color: appColorsOf(context).secondaryText)),
            ),
        if (mine.isNotEmpty) () => SectionTitle(texts.mandiFollowed),
        for (final c in mine) () => _card(c),
        if (others.isNotEmpty) () => SectionTitle(texts.mandiAll),
        if (others.isNotEmpty && mine.isEmpty && search.isEmpty)
          () => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(texts.mandiFollowHint,
                    style: TextStyle(
                        fontSize: 13,
                        color: appColorsOf(context).secondaryText)),
              ),
        for (final c in others) () => _card(c),
        if (found.isEmpty)
          () => StateMessage(
              icon: Icons.search_off, message: texts.mandiNotFound),
        () => const _Source(),
      ] else
        () => MarketAsync(
              value: overview,
              onRetry: () => ref.invalidate(provider),
              builder: (_) => StateMessage(
                  icon: Icons.currency_rupee,
                  message: updatedOn == null
                      ? texts.mandiNoPrices
                      : texts.mandiNoneHere),
            ),
    ];
    return RefreshIndicator(
      onRefresh: () => ref
          .refresh(provider.future)
          .then<void>((_) {}, onError: (_) {}),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: rows.length,
        itemBuilder: (_, index) => rows[index](),
      ),
    );
  }

  Widget _card(CommodityPrice commodity) => _CommodityCard(
      key: ValueKey(commodity.id),
      commodity: commodity,
      onTap: () =>
          openMarketPage(context, CommodityScreen(id: commodity.id)));
}

class _CommodityCard extends StatelessWidget {
  const _CommodityCard(
      {super.key, required this.commodity, required this.onTap});

  final CommodityPrice commodity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final c = commodity;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    return SurfaceCard(
      onTap: onTap,
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
            if (c.name != c.englishName) Text(c.englishName, style: small),
            const SizedBox(height: 3),
            Text(
                [
                  if (c.lowest != c.highest)
                    texts.mandiRange(
                        formatMoney(c.lowest!), formatMoney(c.highest!)),
                  texts.mandiMarketsValue('${c.markets}'),
                ].join(' · '),
                style: small),
          ]),
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatMoney(c.average!),
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText)),
            const SizedBox(height: 3),
            PriceChange(c.change),
          ]),
        ),
      ]),
    );
  }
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
