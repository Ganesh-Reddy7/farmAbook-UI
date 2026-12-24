import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/session/current_user.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/figure_cards.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/market_providers.dart';
import 'buy_tab.dart';
import 'offers_tab.dart';
import 'orders_tab.dart';
import 'sell_tab.dart';

/// The E-Market tab: buying and selling crops.
class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen>
    with SingleTickerProviderStateMixin {
  /// Only farmers have something to sell.
  late final bool _farmer =
      ref.read(currentUserProvider).valueOrNull?.isFarmer ?? false;
  late final TabController _tabs =
      TabController(length: _farmer ? 4 : 3, vsync: this);

  int get _sell => 1;
  int get _offers => _farmer ? 2 : 1;
  int get _orders => _offers + 1;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final summary = ref.watch(marketSummaryProvider).valueOrNull;
    return ColoredBox(
      color: colors.card,
      child: Column(children: [
        FigureCards(figures: [
          (
            title: texts.marketOrdersToDo,
            value: '${summary?.ordersToDo ?? '–'}',
            icon: Icons.local_shipping_outlined,
            color: Colors.orange,
            onTap: () => _tabs.animateTo(_orders),
          ),
          (
            title: texts.marketOffersToAnswer,
            value: '${summary?.offersToAnswer ?? '–'}',
            icon: Icons.handshake_outlined,
            color: Colors.lightBlue,
            onTap: () => _tabs.animateTo(_offers),
          ),
          if (_farmer)
            (
              title: texts.marketOnSale,
              value: '${summary?.onSale ?? '–'}',
              icon: Icons.storefront,
              color: Colors.green,
              onTap: () => _tabs.animateTo(_sell),
            ),
          (
            title: texts.marketMoneyComing,
            value:
                summary == null ? '–' : formatMoney(summary.moneyComing.round()),
            icon: Icons.account_balance_wallet_outlined,
            color: Colors.green,
            onTap: () => _tabs.animateTo(_orders),
          ),
        ]),
        TabBar(
          controller: _tabs,
          labelColor: colors.accent,
          unselectedLabelColor: colors.secondaryText,
          indicatorColor: colors.accent,
          dividerColor: colors.border,
          labelPadding: EdgeInsets.zero,
          tabs: [
            Tab(text: texts.marketBuy),
            if (_farmer) Tab(text: texts.marketSell),
            Tab(text: texts.marketOffers),
            Tab(text: texts.marketOrders),
          ],
        ),
        Expanded(
          child: TabBarView(controller: _tabs, children: [
            const BuyTab(),
            if (_farmer) const SellTab(),
            OffersTab(farmer: _farmer),
            OrdersTab(farmer: _farmer),
          ]),
        ),
      ]),
    );
  }
}
