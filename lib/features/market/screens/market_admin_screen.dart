import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/market_admin.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/market_widgets.dart';
import 'admin_queues.dart';
import 'inspections_screen.dart';

final adminOverviewProvider = FutureProvider.autoDispose<AdminOverview>((ref) {
  ref.watch(marketVersionProvider);
  return ref.watch(marketAdminServiceProvider).getOverview();
});

/// What waits for an admin, and how the market does.
class MarketAdminScreen extends ConsumerWidget {
  const MarketAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    return ProfilePage(
      title: texts.adminMarket,
      child: MarketAsync(
        value: ref.watch(adminOverviewProvider),
        onRetry: () => ref.invalidate(adminOverviewProvider),
        builder: (overview) => RefreshIndicator(
          onRefresh: () => ref
              .refresh(adminOverviewProvider.future)
              .then<void>((_) {}, onError: (_) {}),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _queues(context, overview),
              _figures(texts, overview),
              if (overview.topCrops.isNotEmpty) _crops(context, overview),
              if (overview.topRegions.isNotEmpty) _regions(context, overview),
              if (overview.months.isNotEmpty) _months(context, overview),
            ],
          ),
        ),
      ),
    );
  }

  Widget _queues(BuildContext context, AdminOverview o) {
    final texts = context.texts;
    ProfileTile tile(IconData icon, String title, int count, Widget page) =>
        ProfileTile(
            icon: icon,
            title: title,
            value: '$count',
            onTap: () => openMarketPage(context, page));
    return TileGroup(title: texts.adminWaiting, children: [
      tile(Icons.badge_outlined, texts.adminVerifications, o.verifications,
          const VerificationQueue()),
      tile(Icons.payments_outlined, texts.adminPayments, o.payments,
          const PaymentQueue()),
      tile(Icons.outbox_outlined, texts.adminPayouts, o.payouts,
          const PayoutQueue()),
      tile(Icons.report_problem_outlined, texts.adminDisputes, o.disputes,
          const DisputeQueue()),
      tile(Icons.fact_check_outlined, texts.adminInspections, o.inspections,
          const InspectionQueue()),
    ]);
  }

  Widget _figures(AppTexts texts, AdminOverview o) => SurfaceCard(
        child: Column(children: [
          DetailRow(texts.adminActiveListings, '${o.activeListings}'),
          DetailRow(texts.adminOpenOrders, '${o.openOrders}'),
          DetailRow(texts.adminMoneyHeld, formatMoney(o.moneyHeld)),
          DetailRow(texts.adminSales, formatMoney(o.sales), bold: true),
        ]),
      );

  Widget _section(String title, List<Widget> rows) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(title),
        SurfaceCard(child: Column(children: rows)),
      ]);

  Widget _crops(BuildContext context, AdminOverview o) =>
      _section(context.texts.adminTopCrops, [
        for (final row in o.topCrops)
          DetailRow(
              row.crop,
              '${formatMoney(row.amount)}\n'
              '${context.texts.quintalsValue(formatNumber(row.quantity))} · '
              '${context.texts.marketAverageValue(formatMoney(row.average))}'),
      ]);

  Widget _regions(BuildContext context, AdminOverview o) =>
      _section(context.texts.adminTopRegions, [
        for (final row in o.topRegions)
          DetailRow(row.place,
              context.texts.quintalsValue(formatNumber(row.quantity))),
      ]);

  Widget _months(BuildContext context, AdminOverview o) =>
      _section(context.texts.adminMonths, [
        for (final row in o.months.reversed)
          DetailRow(DateFormat('MMM yyyy').format(row.month),
              '${formatMoney(row.amount)} (${row.orders})'),
      ]);
}
