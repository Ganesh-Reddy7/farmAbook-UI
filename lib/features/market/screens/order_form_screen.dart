import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import 'order_screen.dart';

/// Orders from one farmer. Larger quantities go through BulkOrderScreen.
class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key, required this.listing});

  final Listing listing;

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quantity = parseAmount(_quantity.text) ?? 0;
    return ProfilePage(
      title: context.texts.marketPlaceOrder,
      child: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          ListingCard(listing: widget.listing, onTap: () {}),
          SectionTitle(context.texts.marketHowMuch),
          QuantityField(
              controller: _quantity,
              listing: widget.listing,
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          OrderCheckout(
            total: quantity * widget.listing.price,
            validate: () => _form.currentState!.validate(),
            lines: () => [
              (listing: widget.listing, quantity: parseAmount(_quantity.text)!)
            ],
          ),
        ]),
      ),
    );
  }
}

/// Asks for a quantity that the listing allows.
class QuantityField extends StatelessWidget {
  const QuantityField(
      {super.key,
      required this.controller,
      required this.listing,
      this.onChanged});

  final TextEditingController controller;
  final Listing listing;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final range = texts.marketQuantityBetween(
        formatNumber(listing.minOrder), formatNumber(listing.quantity));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppTextField(
        label: texts.marketQuantityQuintals,
        icon: Icons.scale_outlined,
        controller: controller,
        decimal: true,
        onChanged: onChanged,
        validator: (text) {
          final value = parseAmount(text);
          return value == null ||
                  value < listing.minOrder ||
                  value > listing.quantity
              ? range
              : null;
        },
      ),
      const SizedBox(height: 4),
      Text('$range. ${texts.quintalHint}.',
          style: TextStyle(
              fontSize: 12, color: appColorsOf(context).secondaryText)),
    ]);
  }
}

/// Address, total and the button that places an order. Must be in a Form.
class OrderCheckout extends ConsumerStatefulWidget {
  const OrderCheckout(
      {super.key,
      required this.total,
      required this.validate,
      required this.lines});

  final double total;
  final bool Function() validate;
  final List<({Listing listing, double quantity})> Function() lines;

  @override
  ConsumerState<OrderCheckout> createState() => _OrderCheckoutState();
}

class _OrderCheckoutState extends ConsumerState<OrderCheckout> {
  final _address = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fillAddress();
  }

  Future<void> _fillAddress() async {
    try {
      final profile = await ref.read(marketProfileProvider.future);
      if (mounted && _address.text.isEmpty) {
        _address.text = profile.address ?? '';
      }
    } catch (_) {
      // The buyer can type it
    }
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (!widget.validate()) return;
    if (!await ensureCanBuy(context, ref) || !mounted) return;
    setState(() => _saving = true);
    String? orderId;
    final done = await runMarketAction(context, ref, () async {
      orderId = await ref
          .read(marketServiceProvider)
          .placeOrder(widget.lines(), _address.text.trim());
    }, done: context.texts.marketOrderPlaced);
    if (!mounted) return;
    setState(() => _saving = false);
    if (done) {
      Navigator.of(context)
          .pushReplacement(SlideFromRightRoute(page: OrderScreen(id: orderId!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppTextField(
        label: texts.marketDeliveryAddress,
        icon: Icons.home_outlined,
        controller: _address,
        maxLength: 500,
        maxLines: 3,
        validator: (text) =>
            (text ?? '').trim().isEmpty ? texts.marketFieldNeeded : null,
      ),
      const SizedBox(height: 10),
      DetailRow(texts.total, formatMoney(widget.total), bold: true),
      Text(texts.marketOrderHint,
          style: TextStyle(
              fontSize: 13, color: appColorsOf(context).secondaryText)),
      const SizedBox(height: 16),
      AppSaveButton(
          label: texts.marketPlaceOrder, saving: _saving, onPressed: _place),
    ]);
  }
}
