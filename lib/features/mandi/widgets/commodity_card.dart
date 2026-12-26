import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

import '../models/mandi_price.dart';
import 'crop_picture.dart';
import 'favorite_star.dart';
import 'price_change.dart';
import 'price_range.dart';

/// Latest price of a crop in a region.
class CommodityCard extends StatelessWidget {
  const CommodityCard(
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
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 4),
      onTap: onTap,
      child: Column(children: [
        Row(children: [
          CropPicture(c.englishName),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText)),
              if (c.name != c.englishName) Text(c.englishName, style: small),
              const SizedBox(height: 2),
              Text(texts.mandiMarketsValue('${c.markets}'), style: small),
            ]),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatMoney(c.average!),
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText)),
              const SizedBox(height: 4),
              PriceChange(c.change, percent: c.changePercent),
            ]),
          ),
          const SizedBox(width: 8),
        ]),
        const SizedBox(height: 2),
        Row(children: [
          Expanded(
            child: c.lowest == c.highest
                ? const SizedBox()
                : PriceRange(
                    low: c.lowest!, price: c.average!, high: c.highest!),
          ),
          const SizedBox(width: 6),
          FavoriteStar(c),
        ]),
      ]),
    );
  }
}

/// A crop that has no recent price in the region.
class NoPriceCard extends StatelessWidget {
  const NoPriceCard(
      {super.key,
      required this.name,
      required this.englishName,
      this.star,
      this.onTap});

  final String name;
  final String englishName;
  final Widget? star;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      onTap: onTap,
      child: Row(children: [
        Opacity(opacity: 0.6, child: CropPicture(englishName)),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
            const SizedBox(height: 2),
            Text(context.texts.mandiCropNoPrice,
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          ]),
        ),
        if (star != null) star!,
      ]),
    );
  }
}
