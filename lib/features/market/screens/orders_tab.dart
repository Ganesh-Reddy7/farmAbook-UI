import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_enums.dart';
import '../models/market_order.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import '../widgets/order_widgets.dart';
import '../widgets/paged_list.dart';
import 'order_screen.dart';

/// Orders as a farmer and as a buyer.
class OrdersTab extends ConsumerStatefulWidget {
  const OrdersTab({super.key, required this.farmer});

  final bool farmer;

  @override
  ConsumerState<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<OrdersTab>
    with AutomaticKeepAliveClientMixin {
  late var _side = widget.farmer ? TradeSide.selling : TradeSide.buying;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final texts = context.texts;
    final side = _side;
    return PagedList<OrderSummary>(
      query: side,
      load: (page) => ref.read(marketServiceProvider).getOrders(side, page),
      emptyIcon: Icons.receipt_long_outlined,
      emptyMessage: texts.marketNoOrders,
      header: [
        if (widget.farmer)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MarketSegments<TradeSide>(
              values: const [TradeSide.selling, TradeSide.buying],
              label: (side) => side == TradeSide.selling
                  ? texts.marketSales
                  : texts.marketPurchases,
              selected: side,
              onSelected: (side) => setState(() => _side = side),
            ),
          ),
      ],
      itemBuilder: (order) => OrderCard(
          order: order,
          onTap: () => openMarketPage(context, OrderScreen(id: order.id))),
    );
  }
}
