import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing.dart';
import '../providers/market_providers.dart';
import '../widgets/listing_card.dart';
import '../widgets/market_actions.dart';
import '../widgets/paged_list.dart';
import 'edit_listing_screen.dart';
import 'listing_screen.dart';

/// The farmer's own crops on sale.
class SellTab extends ConsumerStatefulWidget {
  const SellTab({super.key});

  @override
  ConsumerState<SellTab> createState() => _SellTabState();
}

class _SellTabState extends ConsumerState<SellTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _open(String id) => openMarketPage(context, ListingScreen(id: id));

  Future<void> _add() async {
    final id =
        await openMarketPage<String>(context, const EditListingScreen());
    // Photos are added there
    if (id != null && mounted) _open(id);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'sell-crop',
        backgroundColor: appColorsOf(context).accent,
        foregroundColor: Colors.black87,
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(context.texts.marketAddListing),
      ),
      body: PagedList<Listing>(
        query: 'mine',
        load: ref.read(marketServiceProvider).getMyListings,
        emptyIcon: Icons.storefront,
        emptyMessage: context.texts.marketNoListings,
        bottomSpace: 88,
        itemBuilder: (listing) => ListingCard(
            listing: listing, own: true, onTap: () => _open(listing.id)),
      ),
    );
  }
}
