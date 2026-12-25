import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../providers/market_providers.dart';
import '../screens/order_forms.dart';
import 'market_actions.dart';
import 'market_widgets.dart';

/// Says what happens now, with the buttons for it when it is the user's turn.
class OrderNextStep extends ConsumerWidget {
  const OrderNextStep({super.key, required this.detail});

  final OrderDetail detail;

  String get _id => detail.order.id;

  String _text(AppTexts t) {
    final buying = detail.buying;
    final waiting = detail.itemsWith(OrderItemStatus.pending).isNotEmpty;
    final toHandOver = detail.itemsWith(OrderItemStatus.accepted).isNotEmpty;
    return switch (detail.order.status) {
      // A farmer who declined has nothing more to do with the order
      _ when !detail.items.any((item) => item.status.isLive) &&
            detail.order.status != OrderStatus.refunded =>
        t.marketDoCancelled,
      OrderStatus.awaitingFarmers => buying
          ? t.marketDoFarmersWait
          : waiting
              ? t.marketDoConfirm
              : t.marketDoOthersConfirm,
      OrderStatus.awaitingPayment =>
        buying ? t.marketDoPay : t.marketDoWaitPay,
      OrderStatus.paymentReview =>
        buying ? t.marketDoReview : t.marketDoWaitPay,
      OrderStatus.paid => buying ? t.marketDoPickup : t.marketDoWaitPickup,
      OrderStatus.pickupScheduled => buying
          ? t.marketDoWaitHandOver
          : toHandOver
              ? t.marketDoHandOver
              : t.marketDoWaitReceive,
      OrderStatus.inTransit =>
        buying ? t.marketDoReceive : t.marketDoWaitReceive,
      OrderStatus.completed => buying ? t.marketDoRate : t.marketDoPaidOut,
      OrderStatus.disputed => t.marketDoDispute,
      OrderStatus.refunded => t.marketDoRefunded,
      OrderStatus.cancelled => t.marketDoCancelled,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final dueAt = detail.order.dueAt;
    final buttons = _buttons(context, ref);
    return SurfaceCard(
      tint: colors.accent,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(texts.marketNextStep,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        const SizedBox(height: 4),
        Text(_text(texts),
            style: TextStyle(
                fontSize: 15, height: 1.35, color: colors.primaryText)),
        if (dueAt != null) ...[
          const SizedBox(height: 4),
          Text(texts.marketUntil(formatDateTime(dueAt)),
              style: const TextStyle(fontSize: 13, color: Colors.orange)),
        ],
        for (final button in buttons) ...[const SizedBox(height: 10), button],
      ]),
    );
  }

  List<Widget> _buttons(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final service = ref.read(marketServiceProvider);
    final status = detail.order.status;
    if (detail.selling) {
      return [
        if (status == OrderStatus.awaitingFarmers)
          for (final item in detail.itemsWith(OrderItemStatus.pending))
            _pair(
              MarketButton(
                label: texts.marketDecline,
                danger: true,
                onPressed: () => _asked(context, ref,
                    title: texts.marketDeclineOrderQ,
                    message: texts.marketDeclineOrderText,
                    yes: texts.marketDecline,
                    action: () =>
                        service.answerItem(_id, item.id, accept: false)),
              ),
              MarketButton(
                label: texts.marketConfirmCrop,
                primary: true,
                onPressed: () => runMarketAction(context, ref,
                    () => service.answerItem(_id, item.id, accept: true)),
              ),
            ),
        if (status == OrderStatus.pickupScheduled)
          for (final item in detail.itemsWith(OrderItemStatus.accepted))
            MarketButton(
              label: texts.marketHandOver,
              icon: Icons.check,
              primary: true,
              onPressed: () => _asked(context, ref,
                  title: texts.marketHandOverQ,
                  message: texts.marketHandOverText(
                      detail.shipment?.vehicleNumber ?? ''),
                  yes: texts.marketHandOver,
                  action: () => service.handOver(_id, item.id)),
            ),
      ];
    }
    return [
      if (status == OrderStatus.awaitingPayment && detail.payTo != null)
        PaymentForm(
            orderId: _id,
            orderNumber: detail.order.number,
            payTo: detail.payTo!,
            lastPayment: detail.payment),
      if (status == OrderStatus.paid ||
          (status == OrderStatus.pickupScheduled &&
              detail.itemsWith(OrderItemStatus.handedOver).isEmpty))
        MarketButton(
          label: status == OrderStatus.paid
              ? texts.marketSchedulePickup
              : texts.marketChangePickup,
          icon: Icons.local_shipping_outlined,
          primary: status == OrderStatus.paid,
          onPressed: () => showMarketSheet<void>(
              context,
              texts.marketSchedulePickup,
              (_) => PickupForm(orderId: _id, shipment: detail.shipment)),
        ),
      if (status == OrderStatus.inTransit)
        MarketButton(
          label: texts.marketConfirmDelivery,
          icon: Icons.check,
          primary: true,
          onPressed: () => _asked(context, ref,
              title: texts.marketConfirmDeliveryQ,
              message: texts.marketConfirmDeliveryText,
              yes: texts.marketConfirmDelivery,
              action: () => service.confirmDelivery(_id)),
        ),
    ];
  }

  Widget _pair(Widget left, Widget right) => Row(children: [
        Expanded(child: left),
        const SizedBox(width: 8),
        Expanded(child: right),
      ]);

  Future<void> _asked(BuildContext context, WidgetRef ref,
      {required String title,
      required String message,
      required String yes,
      required Future<void> Function() action}) async {
    final sure = await confirm(context,
        title: title, message: message, confirmLabel: yes);
    if (sure && context.mounted) await runMarketAction(context, ref, action);
  }
}
