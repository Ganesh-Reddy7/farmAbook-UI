import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

import '../models/listing.dart';
import '../models/market_enums.dart';
import 'market_photo.dart';
import 'market_widgets.dart';

/// A crop on sale in a list. [own] shows its status instead of the seller.
class ListingCard extends StatelessWidget {
  const ListingCard(
      {super.key, required this.listing, required this.onTap, this.own = false});

  final Listing listing;
  final VoidCallback onTap;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return SurfaceCard(
      onTap: onTap,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MarketPhoto(fileId: listing.photoId, size: 76),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
            const SizedBox(height: 2),
            Text(texts.perQuintalValue(formatMoney(listing.price)),
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.green)),
            const SizedBox(height: 2),
            Text(
                '${texts.quintalsValue(formatNumber(listing.quantity))} · ${listing.districtName}',
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (own) ListingStatusTag(listing),
              ListingTags(listing),
            ]),
            if (!own) ...[
              const SizedBox(height: 6),
              PersonLine(listing.seller),
            ],
          ]),
        ),
      ]),
    );
  }
}

class ListingStatusTag extends StatelessWidget {
  const ListingStatusTag(this.listing, {super.key});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return switch (listing.status) {
      ListingStatus.closed => MarketTag(texts.marketClosed, color: Colors.grey),
      _ when listing.soldOut =>
        MarketTag(texts.marketSoldOut, color: Colors.blue),
      ListingStatus.paused =>
        MarketTag(texts.marketPaused, color: Colors.orange),
      ListingStatus.active =>
        MarketTag(texts.marketOnSale, color: Colors.green),
    };
  }
}

/// Grade, organic and inspection.
class ListingTags extends StatelessWidget {
  const ListingTags(this.listing, {super.key});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Wrap(spacing: 6, runSpacing: 6, children: [
      MarketTag(listing.grade.short(texts), color: Colors.teal),
      if (listing.organic)
        MarketTag(texts.marketOrganic, color: Colors.green, icon: Icons.eco),
      if (listing.inspection == InspectionStatus.passed)
        MarketTag(texts.marketInspected,
            color: Colors.lightBlue, icon: Icons.fact_check_outlined),
    ]);
  }
}
