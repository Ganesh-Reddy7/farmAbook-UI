import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_notice.dart';
import '../models/market_page.dart';
import '../providers/market_providers.dart';
import '../widgets/market_actions.dart';
import '../widgets/paged_list.dart';
import 'listing_screen.dart';
import 'market_profile_screen.dart';
import 'order_screen.dart';

/// Opens the notifications and shows how many are new.
class MarketNoticeButton extends ConsumerWidget {
  const MarketNoticeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(marketSummaryProvider).valueOrNull?.unread ?? 0;
    return IconButton(
      tooltip: context.texts.marketNotifications,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: Icon(Icons.notifications_outlined,
            color: appColorsOf(context).primaryText),
      ),
      onPressed: () => openMarketPage(context, const MarketNoticesScreen()),
    );
  }
}

/// What happened with the user's offers, samples and orders.
class MarketNoticesScreen extends ConsumerWidget {
  const MarketNoticesScreen({super.key});

  Future<MarketPage<MarketNotice>> _load(WidgetRef ref, int page) async {
    final service = ref.read(marketServiceProvider);
    final notices = await service.getNotices(page);
    if (notices.items.any((notice) => !notice.read)) {
      // The number on the bell goes away, the list still shows what was new
      service.markNoticesRead().then((_) {
        if (ref.context.mounted) ref.invalidate(marketSummaryProvider);
      }, onError: (_) {});
    }
    return notices;
  }

  void _open(BuildContext context, MarketNotice notice) {
    final page = notice.orderId != null
        ? OrderScreen(id: notice.orderId!)
        : notice.listingId != null
            ? ListingScreen(id: notice.listingId!)
            : const MarketProfileScreen();
    openMarketPage(context, page);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    return ProfilePage(
      title: context.texts.marketNotifications,
      child: PagedList<MarketNotice>(
        query: 'notices',
        load: (page) => _load(ref, page),
        emptyIcon: Icons.notifications_none,
        emptyMessage: context.texts.marketNoNotifications,
        itemBuilder: (notice) => SurfaceCard(
          tint: notice.read ? null : colors.accent,
          onTap: () => _open(context, notice),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(notice.text(context.texts),
                style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight:
                        notice.read ? FontWeight.w400 : FontWeight.w600,
                    color: colors.primaryText)),
            const SizedBox(height: 4),
            Text(formatDateTime(notice.createdAt),
                style: TextStyle(fontSize: 12, color: colors.secondaryText)),
          ]),
        ),
      ),
    );
  }
}
