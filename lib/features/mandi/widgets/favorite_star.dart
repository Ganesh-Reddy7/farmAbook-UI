import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mandi_price.dart';
import '../providers/mandi_providers.dart';

/// Adds a crop to the favorites or removes it, and shows why if that fails.
Future<void> toggleFavorite(
    BuildContext context, WidgetRef ref, CommodityPrice commodity) async {
  final service = ref.read(mandiServiceProvider);
  try {
    await (commodity.followed
        ? service.unfollow(commodity.id)
        : service.follow(commodity.id));
    if (!context.mounted) return;
    ref.invalidate(commodityProvider);
    ref.invalidate(mandiOverviewProvider);
  } catch (e) {
    if (context.mounted) showMessage(context, apiErrorText(e));
  }
}

class FavoriteStar extends ConsumerStatefulWidget {
  const FavoriteStar(this.commodity, {super.key});

  final CommodityPrice commodity;

  @override
  ConsumerState<FavoriteStar> createState() => _FavoriteStarState();
}

class _FavoriteStarState extends ConsumerState<FavoriteStar> {
  bool _saving = false;

  @override
  void didUpdateWidget(FavoriteStar old) {
    super.didUpdateWidget(old);
    if (old.commodity.followed != widget.commodity.followed) _saving = false;
  }

  Future<void> _tap() async {
    if (_saving) return;
    setState(() => _saving = true);
    await toggleFavorite(context, ref, widget.commodity);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    // Shows the new state at once
    final on = widget.commodity.followed != _saving;
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip:
          widget.commodity.followed ? texts.mandiUnfollow : texts.mandiFollow,
      icon: Icon(on ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 24,
          color:
              on ? Colors.amber.shade600 : appColorsOf(context).secondaryText),
      onPressed: _tap,
    );
  }
}
