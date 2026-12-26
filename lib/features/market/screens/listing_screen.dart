import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../models/market_enums.dart';
import '../models/market_person.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';
import 'edit_listing_screen.dart';
import 'order_form_screen.dart';

/// One crop on sale: for buyers to order, for its farmer to manage.
class ListingScreen extends ConsumerWidget {
  const ListingScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(listingProvider(id));
    final onlyInspector =
        ref.watch(currentUserProvider).valueOrNull?.isOnlyInspector ?? false;
    return ProfilePage(
      title: detail.valueOrNull?.listing.cropName ?? '',
      child: MarketAsync(
        value: detail,
        onRetry: () => ref.invalidate(listingProvider(id)),
        builder: (detail) => Column(children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref
                  .refresh(listingProvider(id).future)
                  .then<void>((_) {}, onError: (_) {}),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _Files(detail: detail, kind: ListingFileKind.photo),
                  _Top(detail: detail),
                  _Details(detail: detail),
                  if (detail.own ||
                      detail.filesOf(ListingFileKind.certificate).isNotEmpty) ...[
                    SectionTitle(context.texts.marketCertificates),
                    _Files(detail: detail, kind: ListingFileKind.certificate),
                  ],
                  _Inspection(detail: detail),
                  if (!detail.own) _Seller(detail.listing.seller),
                  _Reviews(detail.ratings),
                ],
              ),
            ),
          ),
          if (detail.own)
            _OwnerActions(detail: detail)
          else if (detail.listing.onSale && !onlyInspector)
            _BuyerActions(detail: detail),
        ]),
      ),
    );
  }
}

/// Photos or certificates in a row that scrolls sideways. Their farmer can add
/// and remove them.
class _Files extends ConsumerWidget {
  const _Files({required this.detail, required this.kind});

  final ListingDetail detail;
  final ListingFileKind kind;

  /// As many as the backend accepts.
  int get _max => kind == ListingFileKind.photo ? 5 : 3;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final photo = await chooseMarketPhoto(context, ref);
    if (photo == null || !context.mounted) return;
    await runMarketAction(
        context,
        ref,
        () => ref
            .read(marketServiceProvider)
            .addFile(detail.listing.id, kind, photo));
  }

  Future<void> _remove(
      BuildContext context, WidgetRef ref, ListingFile file) async {
    final yes = await confirm(context,
        title: context.texts.marketRemoveFileQ,
        message: context.texts.marketRemoveFileText,
        confirmLabel: context.texts.remove);
    if (!yes || !context.mounted) return;
    await runMarketAction(
        context,
        ref,
        () => ref
            .read(marketServiceProvider)
            .deleteFile(detail.listing.id, file.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = detail.filesOf(kind);
    final canChange =
        detail.own && detail.listing.status != ListingStatus.closed;
    if (files.isEmpty && !canChange) return const SizedBox.shrink();
    final size = kind == ListingFileKind.photo ? 170.0 : 110.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (files.isNotEmpty)
        SizedBox(
          height: size,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: files.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => Stack(children: [
              MarketPhoto(fileId: files[index].id, size: size, canOpen: true),
              if (canChange)
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton.filled(
                    tooltip: context.texts.remove,
                    style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white),
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => _remove(context, ref, files[index]),
                  ),
                ),
            ]),
          ),
        ),
      if (canChange && files.length < _max)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: MarketButton(
            icon: Icons.add_a_photo_outlined,
            label: kind == ListingFileKind.photo
                ? context.texts.marketAddPhoto
                : context.texts.marketAddCertificate,
            onPressed: () => _add(context, ref),
          ),
        ),
      const SizedBox(height: 14),
    ]);
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.detail});

  final ListingDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final listing = detail.listing;
    final msp = detail.msp;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(listing.title,
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.primaryText)),
      const SizedBox(height: 4),
      Text(texts.perQuintalValue(formatMoney(listing.price)),
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: Colors.green)),
      if (msp != null)
        Text(texts.marketMspValue(formatMoney(msp)),
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        if (detail.own || !listing.onSale) ListingStatusTag(listing),
        ListingTags(listing),
        MarketTag(
            listing.negotiable
                ? texts.marketNegotiableShort
                : texts.marketFixedPrice,
            color: Colors.orange),
      ]),
    ]);
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.detail});

  final ListingDetail detail;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final listing = detail.listing;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(texts.marketDetails),
      SurfaceCard(
        child: Column(children: [
          DetailRow(texts.marketLeft,
              texts.quintalsValue(formatNumber(listing.quantity)),
              bold: true),
          DetailRow(texts.marketSmallestOrder,
              texts.quintalsValue(formatNumber(listing.minOrder))),
          DetailRow(texts.marketGrade, listing.grade.label(texts)),
          if (detail.moisture != null)
            DetailRow(texts.marketMoistureLabel,
                '${formatNumber(detail.moisture!)}%'),
          if (detail.harvestDate != null)
            DetailRow(texts.marketHarvestLabel, formatDate(detail.harvestDate!)),
          DetailRow(
              texts.marketAvailableFrom, formatDate(listing.availableFrom)),
          DetailRow(texts.marketPlace,
              '${detail.villageName}, ${listing.districtName}, ${listing.stateName}'),
        ]),
      ),
      if (detail.description != null)
        Text(detail.description!,
            style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: appColorsOf(context).primaryText)),
    ]);
  }
}

class _Inspection extends ConsumerWidget {
  const _Inspection({required this.detail});

  final ListingDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final status = detail.listing.inspection;
    if (status == InspectionStatus.none && !detail.own) {
      return const SizedBox.shrink();
    }
    final colors = appColorsOf(context);
    final (label, color) = switch (status) {
      InspectionStatus.passed => (texts.marketInspectionPassed, Colors.green),
      InspectionStatus.failed =>
        (texts.marketInspectionFailed, Colors.redAccent),
      InspectionStatus.requested =>
        (texts.marketInspectionRequested, Colors.orange),
      InspectionStatus.none => ('', Colors.grey),
    };
    final canAsk = detail.own &&
        detail.listing.onSale &&
        (status == InspectionStatus.none || status == InspectionStatus.failed);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(texts.marketInspectionReport),
      if (status != InspectionStatus.none) MarketTag(label, color: color),
      if (detail.inspectionNote != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(detail.inspectionNote!,
              style: TextStyle(fontSize: 14, color: colors.primaryText)),
        ),
      for (final file in detail.filesOf(ListingFileKind.inspectionReport))
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: MarketPhoto(fileId: file.id, size: 110, canOpen: true),
        ),
      if (canAsk) ...[
        Text(texts.marketInspectionHint,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        const SizedBox(height: 8),
        MarketButton(
          label: texts.marketAskInspection,
          icon: Icons.fact_check_outlined,
          onPressed: () => runMarketAction(
              context,
              ref,
              () => ref
                  .read(marketServiceProvider)
                  .requestInspection(detail.listing.id),
              done: texts.marketInspectionRequested),
        ),
      ],
    ]);
  }
}

class _Seller extends StatelessWidget {
  const _Seller(this.seller);

  final MarketPerson seller;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(context.texts.marketSeller),
        PersonLine(seller),
        if (seller.rating == null)
          Text(context.texts.marketNoRating,
              style: TextStyle(
                  fontSize: 13, color: appColorsOf(context).secondaryText)),
      ]);
}

class _Reviews extends StatelessWidget {
  const _Reviews(this.ratings);

  final List<MarketRating> ratings;

  @override
  Widget build(BuildContext context) {
    if (ratings.isEmpty) return const SizedBox.shrink();
    final colors = appColorsOf(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(context.texts.marketReviews),
      for (final rating in ratings)
        SurfaceCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Stars(rating.stars),
              const SizedBox(width: 8),
              Expanded(
                child: Text(rating.buyerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 13, color: colors.secondaryText)),
              ),
            ]),
            if (rating.comment != null) ...[
              const SizedBox(height: 4),
              Text(rating.comment!,
                  style: TextStyle(fontSize: 14, color: colors.primaryText)),
            ],
          ]),
        ),
    ]);
  }
}

/// The buttons below the page.
class _Bar extends StatelessWidget {
  const _Bar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
            border: Border(top: BorderSide(color: appColorsOf(context).border))),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );
}

class _BuyerActions extends ConsumerWidget {
  const _BuyerActions({required this.detail});

  final ListingDetail detail;

  Future<void> _order(BuildContext context, WidgetRef ref) async {
    if (!await ensureCanBuy(context, ref) || !context.mounted) return;
    await openMarketPage(context, OrderFormScreen(listing: detail.listing));
  }

  Future<void> _offer(BuildContext context, WidgetRef ref) async {
    if (!await ensureCanBuy(context, ref) || !context.mounted) return;
    await showMarketSheet<void>(context, context.texts.marketMakeOffer,
        (_) => _OfferForm(listing: detail.listing));
  }

  Future<void> _sample(BuildContext context, WidgetRef ref) async {
    if (!await ensureCanBuy(context, ref) || !context.mounted) return;
    final texts = context.texts;
    final yes = await confirm(context,
        title: texts.marketAskSampleQ,
        message: texts.marketAskSampleText,
        confirmLabel: texts.marketAskSample);
    if (!yes || !context.mounted) return;
    await runMarketAction(context, ref,
        () => ref.read(marketServiceProvider).requestSample(detail.listing.id),
        done: texts.marketSampleAsked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return _Bar(children: [
      MarketButton(
          label: texts.marketOrderNow,
          primary: true,
          onPressed: () => _order(context, ref)),
      const SizedBox(height: 8),
      MarketActions([
        if (detail.listing.negotiable)
          MarketButton(
              label: texts.marketMakeOffer,
              onPressed: () => _offer(context, ref)),
        MarketButton(
            label: texts.marketAskSample,
            onPressed: () => _sample(context, ref)),
      ]),
    ]);
  }
}

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({required this.listing});

  final Listing listing;

  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _message = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final sent = await runMarketAction(
        context,
        ref,
        () => ref.read(marketServiceProvider).sendOffer(widget.listing.id,
            quantity: parseAmount(_quantity.text)!,
            price: parseAmount(_price.text)!,
            message: _message.text.trim()),
        done: context.texts.marketOfferSent);
    if (!mounted) return;
    setState(() => _saving = false);
    if (sent) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Form(
      key: _form,
      child: Column(children: [
        QuantityField(controller: _quantity, listing: widget.listing),
        const SizedBox(height: 14),
        AppTextField(
          label: texts.marketYourPrice,
          icon: Icons.currency_rupee,
          controller: _price,
          decimal: true,
          validator: (text) => parseAmount(text, min: 1) == null
              ? texts.marketEnterNumber
              : null,
        ),
        const SizedBox(height: 14),
        AppTextField(
            label: texts.marketMessage,
            icon: Icons.chat_bubble_outline,
            controller: _message,
            maxLength: 300,
            maxLines: 3),
        const SizedBox(height: 18),
        AppSaveButton(
            label: texts.marketSendOffer, saving: _saving, onPressed: _send),
      ]),
    );
  }
}

class _OwnerActions extends ConsumerWidget {
  const _OwnerActions({required this.detail});

  final ListingDetail detail;

  Future<void> _setStatus(
          BuildContext context, WidgetRef ref, ListingStatus status) =>
      runMarketAction(
          context,
          ref,
          () => ref
              .read(marketServiceProvider)
              .setListingStatus(detail.listing.id, status));

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final texts = context.texts;
    final yes = await confirm(context,
        title: texts.marketCloseListingQ,
        message: texts.marketCloseListingText,
        confirmLabel: texts.marketCloseListing);
    if (yes && context.mounted) {
      await _setStatus(context, ref, ListingStatus.closed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final status = detail.listing.status;
    if (status == ListingStatus.closed) return const SizedBox.shrink();
    final active = status == ListingStatus.active;
    return _Bar(children: [
      MarketActions(
        [
          MarketButton(
              label: active ? texts.marketPause : texts.marketResume,
              icon: active ? Icons.pause : Icons.play_arrow,
              onPressed: () => _setStatus(context, ref,
                  active ? ListingStatus.paused : ListingStatus.active)),
          MarketButton(
              label: texts.marketEditListing,
              icon: Icons.edit_outlined,
              primary: true,
              onPressed: () async {
                await openMarketPage(
                    context, EditListingScreen(detail: detail));
              }),
        ],
        below: MarketButton(
            label: texts.marketCloseListing,
            danger: true,
            quiet: true,
            onPressed: () => _close(context, ref)),
      ),
    ]);
  }
}
