import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';
import 'market_widgets.dart';

Color orderColor(OrderStatus status) => switch (status) {
      OrderStatus.completed => Colors.green,
      OrderStatus.cancelled || OrderStatus.refunded => Colors.grey,
      OrderStatus.disputed => Colors.redAccent,
      OrderStatus.awaitingFarmers ||
      OrderStatus.awaitingPayment ||
      OrderStatus.paymentReview =>
        Colors.orange,
      _ => Colors.lightBlue,
    };

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final OrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    // A farmer sees what became of the own part of the order
    final item = order.itemStatus;
    final own = item != null &&
            (!item.isLive || order.status == OrderStatus.awaitingFarmers)
        ? item
        : null;
    return SurfaceCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(order.cropName,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText)),
          ),
          const SizedBox(width: 8),
          Text(formatMoney(order.amount),
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText)),
        ]),
        const SizedBox(height: 4),
        Text(
            '${texts.quintalsValue(formatNumber(order.quantity))} · '
            '${item == null ? texts.marketFarmersValue('${order.farmers}') : order.buyer.name}',
            style: small),
        const SizedBox(height: 2),
        Text(
            '${texts.marketOrderNumber('${order.number}')} · ${formatDate(order.createdAt)}',
            style: small),
        const SizedBox(height: 8),
        MarketTag(own?.label(texts) ?? order.status.label(texts),
            color: own != null && !own.isLive
                ? Colors.grey
                : orderColor(order.status)),
      ]),
    );
  }
}

/// The way of an order from the farmers' confirmation to the delivery.
class OrderSteps extends StatelessWidget {
  const OrderSteps({super.key, required this.status});

  final OrderStatus status;

  static const _steps = [
    OrderStatus.awaitingFarmers,
    OrderStatus.awaitingPayment,
    OrderStatus.paid,
    OrderStatus.inTransit,
    OrderStatus.completed,
  ];

  String _label(AppTexts texts, OrderStatus step) => switch (step) {
        OrderStatus.paid => texts.marketPickup,
        _ => step.label(texts),
      };

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final done = switch (status) {
      OrderStatus.paymentReview => 1,
      OrderStatus.pickupScheduled => 2,
      OrderStatus.completed => _steps.length,
      _ => _steps.indexOf(status),
    };
    return Column(children: [
      Row(children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0)
            Expanded(
                child: Container(
                    height: 2, color: i <= done ? colors.accent : colors.border)),
          Icon(
              i < done
                  ? Icons.check_circle
                  : i == done
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
              size: 22,
              color: i <= done ? colors.accent : colors.border),
        ],
      ]),
      const SizedBox(height: 6),
      Text(
          done < _steps.length
              ? '${done + 1}/${_steps.length} · ${_label(context.texts, _steps[done])}'
              : status.label(context.texts),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: colors.secondaryText)),
    ]);
  }
}
