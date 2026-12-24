import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_enums.dart';
import '../models/market_person.dart';
import '../models/offer.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import '../widgets/paged_list.dart';
import 'listing_screen.dart';
import 'order_screen.dart';

/// Offers and sample requests, received as a farmer and sent as a buyer.
class OffersTab extends ConsumerStatefulWidget {
  const OffersTab({super.key, required this.farmer});

  final bool farmer;

  @override
  ConsumerState<OffersTab> createState() => _OffersTabState();
}

class _OffersTabState extends ConsumerState<OffersTab>
    with AutomaticKeepAliveClientMixin {
  late var _side = widget.farmer ? TradeSide.selling : TradeSide.buying;
  var _samples = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final texts = context.texts;
    final service = ref.read(marketServiceProvider);
    final header = [
      if (widget.farmer)
        MarketChips<TradeSide>(
          values: const [TradeSide.selling, TradeSide.buying],
          label: (side) => side == TradeSide.selling
              ? texts.marketReceived
              : texts.marketSent,
          selected: _side,
          onSelected: (side) => setState(() => _side = side),
        ),
      MarketChips<bool>(
        values: const [false, true],
        label: (samples) => samples ? texts.marketSamples : texts.marketOffers,
        selected: _samples,
        onSelected: (samples) => setState(() => _samples = samples),
      ),
      const SizedBox(height: 8),
    ];
    final side = _side;
    return _samples
        ? PagedList<SampleRequest>(
            key: const ValueKey('samples'),
            query: side,
            load: (page) => service.getSamples(side, page),
            emptyIcon: Icons.inventory_2_outlined,
            emptyMessage: texts.marketNoSamples,
            header: header,
            itemBuilder: (sample) => _SampleCard(sample: sample, side: side),
          )
        : PagedList<Offer>(
            key: const ValueKey('offers'),
            query: side,
            load: (page) => service.getOffers(side, page),
            emptyIcon: Icons.handshake_outlined,
            emptyMessage: texts.marketNoOffers,
            header: header,
            itemBuilder: (offer) => _OfferCard(offer: offer, side: side),
          );
  }
}

/// What both kinds of cards start with.
class _CardTop extends StatelessWidget {
  const _CardTop(
      {required this.title, required this.person, required this.tag});

  final String title;
  final MarketPerson person;
  final Widget tag;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: appColorsOf(context).primaryText)),
        const SizedBox(height: 3),
        PersonLine(person),
        const SizedBox(height: 8),
        tag,
      ]);
}

class _OfferCard extends ConsumerWidget {
  const _OfferCard({required this.offer, required this.side});

  final Offer offer;
  final TradeSide side;

  /// Whether the user has to answer now.
  bool get _myTurn =>
      offer.status ==
      (side == TradeSide.selling
          ? OfferStatus.pending
          : OfferStatus.countered);

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final texts = context.texts;
    final yes = await confirm(context,
        title: texts.marketAcceptOfferQ,
        message: texts.marketAcceptOfferText(
            formatNumber(offer.quantity), formatMoney(offer.total)),
        confirmLabel: texts.marketAccept);
    if (!yes || !context.mounted) return;
    String? orderId;
    final done = await runMarketAction(context, ref, () async {
      orderId = await ref.read(marketServiceProvider).acceptOffer(offer.id);
    }, done: texts.marketOfferAccepted);
    if (done && context.mounted) {
      await openMarketPage(context, OrderScreen(id: orderId!));
    }
  }

  Future<void> _counter(BuildContext context, WidgetRef ref) async {
    final texts = context.texts;
    final price = await askMarketText(context,
        title: texts.marketCounter,
        label: texts.marketPricePerQuintal,
        confirmLabel: texts.marketSendOffer,
        decimal: true,
        check: (text) => parseAmount(text, min: 1) == null
            ? texts.marketEnterNumber
            : null);
    if (price == null || !context.mounted) return;
    await runMarketAction(
        context,
        ref,
        () => ref
            .read(marketServiceProvider)
            .counterOffer(offer.id, parseAmount(price)!),
        done: texts.marketAnswerSent);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final service = ref.read(marketServiceProvider);
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final selling = side == TradeSide.selling;
    return SurfaceCard(
      onTap: () =>
          openMarketPage(context, ListingScreen(id: offer.listing.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _CardTop(
          title: offer.listing.title,
          person: selling ? offer.buyer : offer.listing.seller,
          tag: MarketTag(offer.status.label(texts),
              color: switch (offer.status) {
                OfferStatus.accepted => Colors.green,
                OfferStatus.pending || OfferStatus.countered => Colors.orange,
                _ => Colors.grey,
              }),
        ),
        const SizedBox(height: 8),
        Text(
            texts.marketOfferFor(
                formatNumber(offer.quantity), formatMoney(offer.price)),
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.primaryText)),
        const SizedBox(height: 2),
        Text(texts.marketListedPrice(formatMoney(offer.listing.price)),
            style: small),
        if (offer.counterPrice != null)
          Text(texts.marketCounterValue(formatMoney(offer.counterPrice!)),
              style: small.copyWith(
                  fontWeight: FontWeight.w600, color: colors.accent)),
        if (offer.message != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('“${offer.message}”', style: small),
          ),
        if (offer.status.isOpen)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(texts.marketValidUntil(formatDateTime(offer.expiresAt)),
                style: small),
          ),
        if (_myTurn) ...[
          const SizedBox(height: 12),
          MarketButton(
              label: texts.marketAccept,
              primary: true,
              onPressed: () => _accept(context, ref)),
          const SizedBox(height: 8),
          Row(children: [
            if (selling) ...[
              Expanded(
                child: MarketButton(
                    label: texts.marketCounter,
                    onPressed: () => _counter(context, ref)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: MarketButton(
                  label: texts.marketReject,
                  danger: true,
                  onPressed: () => runMarketAction(
                      context, ref, () => service.rejectOffer(offer.id),
                      done: texts.marketAnswerSent)),
            ),
          ]),
        ] else if (!selling && offer.status == OfferStatus.pending) ...[
          const SizedBox(height: 12),
          MarketButton(
              label: texts.marketWithdraw,
              danger: true,
              onPressed: () => runMarketAction(
                  context, ref, () => service.withdrawOffer(offer.id))),
        ],
      ]),
    );
  }
}

class _SampleCard extends ConsumerWidget {
  const _SampleCard({required this.sample, required this.side});

  final SampleRequest sample;
  final TradeSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final selling = side == TradeSide.selling;
    Future<void> answer(bool sent) => runMarketAction(
        context,
        ref,
        () => ref
            .read(marketServiceProvider)
            .answerSample(sample.id, sent: sent),
        done: texts.marketAnswerSent);
    return SurfaceCard(
      onTap: () =>
          openMarketPage(context, ListingScreen(id: sample.listing.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _CardTop(
          title: sample.listing.title,
          person: selling ? sample.buyer : sample.listing.seller,
          tag: MarketTag(sample.status.label(texts),
              color: switch (sample.status) {
                SampleStatus.requested => Colors.orange,
                SampleStatus.sent => Colors.green,
                SampleStatus.declined => Colors.grey,
              }),
        ),
        if (sample.address != null) ...[
          const SizedBox(height: 6),
          DetailRow(texts.address, sample.address!),
        ],
        if (sample.buyerPhone != null)
          DetailRow(texts.phoneNumber, sample.buyerPhone!,
              icon: Icons.call,
              onTap: () => callPhone(context, sample.buyerPhone!)),
        if (selling && sample.status == SampleStatus.requested) ...[
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: MarketButton(
                  label: texts.marketDecline,
                  danger: true,
                  onPressed: () => answer(false)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MarketButton(
                  label: texts.marketSampleSentButton,
                  primary: true,
                  onPressed: () => answer(true)),
            ),
          ]),
        ],
      ]),
    );
  }
}
