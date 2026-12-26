import 'dart:convert';

import 'package:farmabook/core/app_info.dart';
import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/pdf/page_pdf.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/invoice_pdf.dart';
import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_photo.dart';
import '../widgets/market_widgets.dart';
import '../widgets/order_next_step.dart';
import '../widgets/order_widgets.dart';
import 'market_profile_screen.dart';
import 'order_forms.dart';

/// One order as its buyer, one of its farmers or an admin sees it.
class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key, required this.id, this.admin = false});

  final String id;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = orderProvider((id: id, admin: admin));
    final order = ref.watch(provider);
    final number = order.valueOrNull?.order.number;
    return ProfilePage(
      title: number == null ? '' : context.texts.marketOrderNumber('$number'),
      child: MarketAsync(
        value: order,
        onRetry: () => ref.invalidate(provider),
        builder: (detail) => RefreshIndicator(
          onRefresh: () => ref
              .refresh(provider.future)
              .then<void>((_) {}, onError: (_) {}),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _Head(detail: detail),
              if (!admin) OrderNextStep(detail: detail),
              if (detail.dispute != null) _Problem(detail.dispute!),
              _Items(detail: detail),
              _People(detail: detail),
              if (detail.shipment != null) _Pickup(detail.shipment!),
              if (detail.payouts.isNotEmpty) _Payouts(detail: detail),
              const SizedBox(height: 12),
              ..._extras(context, ref, detail),
            ],
          ),
        ),
      ),
    );
  }

  /// What can be done besides the next step.
  List<Widget> _extras(
      BuildContext context, WidgetRef ref, OrderDetail detail) {
    final texts = context.texts;
    final status = detail.order.status;
    final canCancel = detail.buying &&
        (status == OrderStatus.awaitingFarmers ||
            status == OrderStatus.awaitingPayment);
    return [
      if (status.isPaid)
        MarketButton(
          label: texts.marketInvoice,
          icon: Icons.picture_as_pdf_outlined,
          onPressed: () async {
            try {
              final pdf = await buildInvoicePdf(detail);
              await ref.read(sharePdfProvider)(
                  pdf, '$appName-${detail.order.number}.pdf');
            } catch (e) {
              if (context.mounted) showMessage(context, apiErrorText(e));
            }
          },
        ),
      if (!admin && status.isUnderWay) ...[
        const SizedBox(height: 8),
        MarketButton(
          label: texts.marketReportProblem,
          icon: Icons.report_problem_outlined,
          danger: true,
          onPressed: () async {
            await openMarketPage(context, ProblemScreen(orderId: id));
          },
        ),
      ],
      if (canCancel)
        MarketButton(
          label: texts.marketCancelOrder,
          danger: true,
          onPressed: () async {
            final yes = await confirm(context,
                title: texts.marketCancelOrderQ,
                message: texts.marketCancelOrderText,
                confirmLabel: texts.marketCancelOrder,
                cancelLabel: texts.marketKeepOrder);
            if (!yes || !context.mounted) return;
            await runMarketAction(context, ref,
                () => ref.read(marketServiceProvider).cancelOrder(id));
          },
        ),
    ];
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final order = detail.order;
    final stopped = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.refunded ||
        order.status == OrderStatus.disputed;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(order.cropName,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.primaryText)),
        const SizedBox(height: 2),
        Text(
            '${context.texts.quintalsValue(formatNumber(order.quantity))} · ${formatMoney(order.amount)}',
            style: TextStyle(fontSize: 15, color: colors.primaryText)),
        const SizedBox(height: 14),
        if (stopped)
          MarketTag(order.status.label(context.texts),
              color: orderColor(order.status))
        else
          OrderSteps(status: order.status),
      ]),
    );
  }
}

class _Items extends ConsumerWidget {
  const _Items({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(detail.selling ? texts.marketYourPart : texts.marketFarmers),
      for (final item in detail.items)
        SurfaceCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!detail.selling) ...[
              PersonLine(item.seller),
              const SizedBox(height: 4),
            ],
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(
                    texts.marketOfferFor(
                        formatNumber(item.quantity), formatMoney(item.price)),
                    style: TextStyle(fontSize: 14, color: colors.primaryText)),
              ),
              const SizedBox(width: 8),
              Text(formatMoney(item.amount),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText)),
            ]),
            const SizedBox(height: 2),
            Text(
                [
                  if (item.variety != null) item.variety!,
                  item.grade.short(texts),
                  item.place,
                ].join(' · '),
                style: small),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: MarketTag(item.status.label(texts),
                  color: item.status.isLive
                      ? item.status == OrderItemStatus.pending
                          ? Colors.orange
                          : Colors.green
                      : Colors.grey),
            ),
            if (item.sellerPhone != null)
              DetailRow(texts.phoneNumber, item.sellerPhone!,
                  icon: Icons.call,
                  onTap: () => callPhone(context, item.sellerPhone!)),
            if (item.rating != null) ...[
              const SizedBox(height: 8),
              Stars(item.rating!.stars),
              if (item.rating!.comment != null)
                Text(item.rating!.comment!, style: small),
            ] else if (detail.buying &&
                item.status == OrderItemStatus.delivered) ...[
              const SizedBox(height: 8),
              MarketButton(
                label: texts.marketRate,
                icon: Icons.star_outline_rounded,
                onPressed: () => showMarketSheet<void>(
                    context,
                    texts.marketRateTitle(item.seller.name),
                    (_) => RatingForm(orderId: detail.order.id, item: item)),
              ),
            ],
          ]),
        ),
    ]);
  }
}

/// Buyer and address, as far as they are known already.
class _People extends StatelessWidget {
  const _People({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final payment = detail.payment;
    return SurfaceCard(
      child: Column(children: [
        if (!detail.buying) DetailRow(texts.marketBuyer, detail.order.buyer.name),
        if (detail.buyerPhone != null)
          DetailRow(texts.phoneNumber, detail.buyerPhone!,
              icon: Icons.call,
              onTap: () => callPhone(context, detail.buyerPhone!)),
        if (detail.deliveryAddress != null)
          DetailRow(texts.marketDeliveryAddress, detail.deliveryAddress!),
        DetailRow(texts.date, formatDate(detail.order.createdAt)),
        if (payment != null)
          DetailRow(texts.marketReference, payment.reference),
      ]),
    );
  }
}

class _Pickup extends StatelessWidget {
  const _Pickup(this.shipment);

  final Shipment shipment;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(texts.marketPickup),
      SurfaceCard(
        child: Column(children: [
          DetailRow(texts.marketPickupDate, formatDate(shipment.pickupDate),
              bold: true),
          DetailRow(texts.marketVehicleNumber, shipment.vehicleNumber,
              bold: true),
          DetailRow(texts.marketDriverName, shipment.driverName),
          DetailRow(texts.marketDriverPhone, shipment.driverPhone,
              icon: Icons.call,
              onTap: () => callPhone(context, shipment.driverPhone)),
        ]),
      ),
    ]);
  }
}

class _Problem extends StatelessWidget {
  const _Problem(this.dispute);

  final Dispute dispute;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final body = TextStyle(fontSize: 14, color: colors.primaryText);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(texts.marketProblem),
      SurfaceCard(
        tint: Colors.redAccent,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(dispute.reason.label(texts),
              style: body.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(texts.marketReportedBy(dispute.openedBy),
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          const SizedBox(height: 6),
          Text(dispute.description, style: body),
          if (dispute.image != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child:
                      PhotoBox(photo: base64Decode(dispute.image!), size: 110)),
            ),
          if (dispute.resolved) ...[
            const Divider(height: 24),
            Text(dispute.resolution ?? '', style: body),
            Text(texts.marketRefundValue(formatMoney(dispute.refund ?? 0)),
                style: body.copyWith(fontWeight: FontWeight.w600)),
          ],
        ]),
      ),
    ]);
  }
}

class _Payouts extends ConsumerWidget {
  const _Payouts({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final admin = detail.side == null;
    final noUpi = !admin && detail.payouts.any((p) => !p.paid && p.upiId == null);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(admin ? texts.adminPayouts : texts.marketPayouts),
      SurfaceCard(
        child: Column(children: [
          for (final payout in detail.payouts) ...[
            DetailRow(
                admin
                    ? payout.payeeName
                    : payout.paid
                        ? texts.marketPayoutPaid(payout.reference ?? '')
                        : texts.marketPayoutDue,
                formatMoney(payout.amount),
                bold: true,
                color: Colors.green),
            if (admin && payout.paid)
              DetailRow('', texts.marketPayoutPaid(payout.reference ?? '')),
          ],
          if (noUpi) ...[
            const SizedBox(height: 6),
            Text(texts.marketAddUpi,
                style: const TextStyle(fontSize: 13, color: Colors.orange)),
            const SizedBox(height: 8),
            MarketButton(
              label: texts.marketProfile,
              onPressed: () async {
                await openMarketPage(context, const MarketProfileScreen());
              },
            ),
          ],
        ]),
      ),
    ]);
  }
}
