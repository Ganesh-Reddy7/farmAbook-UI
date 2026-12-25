import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/cultivation/models/crop_option.dart';
import 'package:farmabook/features/cultivation/screens/select_crop_screen.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../models/region.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import '../widgets/region_fields.dart';
import 'listing_screen.dart';
import 'order_form_screen.dart';

/// Buys a large quantity from as many farmers as it takes.
class BulkOrderScreen extends ConsumerStatefulWidget {
  const BulkOrderScreen({super.key, this.crop, this.region = const Region()});

  final CropOption? crop;
  final Region region;

  @override
  ConsumerState<BulkOrderScreen> createState() => _BulkOrderScreenState();
}

class _BulkOrderScreenState extends ConsumerState<BulkOrderScreen> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  late CropOption? _crop = widget.crop;
  late Region _region = widget.region;
  QualityGrade? _grade;
  Quote? _quote;
  bool _searching = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  /// A found quote is only true for what it was asked for.
  void _change(VoidCallback change) => setState(() {
        change();
        _quote = null;
      });

  Future<void> _chooseCrop() async {
    final crop =
        await openMarketPage<CropOption>(context, const SelectCropScreen());
    if (crop != null && mounted) _change(() => _crop = crop);
  }

  Future<void> _find() async {
    final texts = context.texts;
    if (!_form.currentState!.validate()) return;
    if (_crop == null) return showMessage(context, texts.marketCropNeeded);
    if (_region.state == null) {
      return showMessage(context, texts.marketStateNeeded);
    }
    FocusScope.of(context).unfocus();
    setState(() => _searching = true);
    await runMarketAction(context, ref, () async {
      final quote = await ref.read(marketServiceProvider).getQuote(
          cropId: _crop!.id,
          region: _region,
          minGrade: _grade,
          quantity: parseAmount(_quantity.text)!);
      if (mounted) setState(() => _quote = quote);
    });
    if (mounted) setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final quote = _quote;
    return ProfilePage(
      title: texts.marketBulkBuy,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(texts.marketBulkHint,
              style: TextStyle(fontSize: 14, color: colors.secondaryText)),
          const SizedBox(height: 16),
          AppTapField(
              label: texts.crop,
              icon: Icons.grass,
              value: _crop?.name,
              onTap: _chooseCrop),
          const SizedBox(height: 14),
          RegionFields(
              region: _region,
              onChanged: (region) => _change(() => _region = region)),
          const SizedBox(height: 14),
          AppSelectField<QualityGrade>(
            label: texts.marketMinGrade,
            icon: Icons.workspace_premium_outlined,
            items: QualityGrade.values,
            itemLabel: (grade) => grade.label(texts),
            value: _grade,
            onChanged: (grade) => _change(() => _grade = grade),
            onClear: () => _change(() => _grade = null),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: texts.marketQuantityQuintals,
            icon: Icons.scale_outlined,
            controller: _quantity,
            decimal: true,
            onChanged: (_) {
              if (_quote != null) _change(() {});
            },
            validator: (text) =>
                parseAmount(text) == null ? texts.marketEnterNumber : null,
          ),
          const SizedBox(height: 16),
          if (quote == null)
            AppSaveButton(
                label: texts.marketFindFarmers,
                saving: _searching,
                onPressed: _find)
          else
            ..._result(quote),
        ]),
      ),
    );
  }

  List<Widget> _result(Quote quote) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    if (quote.lines.isEmpty) {
      return [
        StateMessage(
            icon: Icons.search_off, message: texts.marketNothingOnSale)
      ];
    }
    return [
      SectionTitle(texts.marketFarmersValue('${quote.lines.length}')),
      if (quote.missing > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
              texts.marketMissing(formatNumber(quote.quantity),
                  formatNumber(quote.quantity + quote.missing)),
              style: const TextStyle(fontSize: 14, color: Colors.orange)),
        ),
      for (final line in quote.lines)
        SurfaceCard(
          onTap: () =>
              openMarketPage(context, ListingScreen(id: line.listing.id)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PersonLine(line.listing.seller),
            const SizedBox(height: 4),
            Text(
                '${texts.marketOfferFor(formatNumber(line.quantity), formatMoney(line.listing.price))} · '
                '${line.listing.grade.short(texts)}',
                style: TextStyle(fontSize: 14, color: colors.primaryText)),
            Text(line.listing.districtName,
                style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          ]),
        ),
      if (quote.average != null)
        DetailRow(texts.marketPricePerQuintal,
            texts.marketAverageValue(formatMoney(quote.average!))),
      if (quote.suggestion.price != null)
        Text(
            '${texts.marketSuggestedPrice(formatMoney(quote.suggestion.price!))}\n'
            '${quote.suggestion.explain(texts)}',
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
      const SizedBox(height: 14),
      OrderCheckout(
        total: quote.total,
        validate: () => _form.currentState!.validate(),
        lines: () => [
          for (final line in quote.lines)
            (listing: line.listing, quantity: line.quantity)
        ],
      ),
    ];
  }
}
