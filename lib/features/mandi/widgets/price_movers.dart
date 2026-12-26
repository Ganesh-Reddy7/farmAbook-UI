import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

import '../models/mandi_price.dart';
import 'crop_picture.dart';
import 'price_change.dart';

/// The biggest changes next to each other, to swipe through.
class PriceMovers extends StatelessWidget {
  const PriceMovers(this.commodities, {super.key, required this.onTap});

  final List<CommodityPrice> commodities;
  final ValueChanged<CommodityPrice> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final c in commodities)
            Container(
              width: 150,
              margin: const EdgeInsets.only(right: 10),
              child: SurfaceCard(
                gap: 0,
                padding: const EdgeInsets.all(12),
                tint: changeColor(context, c.change!),
                onTap: () => onTap(c),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CropPicture(c.englishName, size: 38),
                      const SizedBox(height: 8),
                      Text(c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.primaryText)),
                      const SizedBox(height: 2),
                      Text(formatMoney(c.average!),
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: colors.primaryText)),
                      const SizedBox(height: 6),
                      PriceChange(c.change, percent: c.changePercent),
                    ]),
              ),
            ),
        ]),
      ),
    );
  }
}
