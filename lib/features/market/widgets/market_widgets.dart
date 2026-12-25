import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_person.dart';
import '../providers/market_providers.dart';

/// A button that cannot be pressed again while its work is running.
class MarketButton extends ConsumerStatefulWidget {
  const MarketButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.danger = false,
  });

  final String label;
  final Future<void> Function() onPressed;
  final IconData? icon;
  final bool primary;
  final bool danger;

  @override
  ConsumerState<MarketButton> createState() => _MarketButtonState();
}

class _MarketButtonState extends ConsumerState<MarketButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final color = widget.danger ? Colors.redAccent : colors.accent;
    // Its work may also be waiting for an answer of the user
    final sending = _busy && ref.watch(marketSendingProvider) > 0;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sending)
          const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2))
        else if (widget.icon != null)
          Icon(widget.icon, size: 18),
        if (sending || widget.icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(widget.label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 12);
    return widget.primary
        ? ElevatedButton(
            onPressed: _busy ? null : _run,
            style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.black87,
                padding: padding,
                shape: shape),
            child: content)
        : OutlinedButton(
            onPressed: _busy ? null : _run,
            style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color.withValues(alpha: 0.5)),
                padding: padding,
                shape: shape),
            child: content);
  }
}

/// Small coloured label, for example the status of an order.
class MarketTag extends StatelessWidget {
  const MarketTag(this.text, {super.key, required this.color, this.icon});

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(text,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ),
      ]),
    );
  }
}

/// Name, verified badge and stars of a seller or buyer.
class PersonLine extends StatelessWidget {
  const PersonLine(this.person, {super.key, this.showRating = true});

  final MarketPerson person;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Row(children: [
      Flexible(
        child: Text(person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
      ),
      if (person.verified) ...[
        const SizedBox(width: 4),
        Icon(Icons.verified,
            size: 15,
            color: Colors.lightBlue,
            semanticLabel: context.texts.marketVerified),
      ],
      if (showRating && person.rating != null) ...[
        const SizedBox(width: 8),
        const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
        const SizedBox(width: 2),
        Text(
            context.texts.marketRatingValue(
                formatNumber(person.rating!), '${person.ratingCount}'),
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
      ],
    ]);
  }
}

/// A label on the left with its value on the right.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value,
      {super.key, this.bold = false, this.color, this.onTap, this.icon});

  final String label;
  final String value;
  final bool bold;
  final Color? color;
  final VoidCallback? onTap;

  /// Shown after the value, for rows that can be tapped.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 2,
            child: Text(label,
                style: TextStyle(fontSize: 14, color: colors.secondaryText)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.end,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                    color: color ?? colors.primaryText)),
          ),
          if (icon != null) ...[
            const SizedBox(width: 6),
            Icon(icon, size: 18, color: colors.accent),
          ],
        ]),
      ),
    );
  }
}

/// Chooses between a few views of the same list.
class MarketChips<T> extends StatelessWidget {
  const MarketChips({
    super.key,
    required this.values,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final List<T> values;
  final String Function(T) label;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Wrap(spacing: 8, children: [
      for (final value in values)
        ChoiceChip(
          showCheckmark: false,
          label: Text(label(value)),
          labelStyle: TextStyle(
              fontSize: 13,
              color: value == selected ? Colors.black87 : colors.primaryText),
          // Transparent would show the theme's surface colour
          color: WidgetStatePropertyAll(
              value == selected ? colors.accent : colors.card),
          side: BorderSide(
              color: value == selected ? colors.accent : colors.border),
          shape: const StadiumBorder(),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ]);
  }
}

/// Loading, error and content of one value. Keeps the old content while it
/// loads again.
class MarketAsync<T> extends StatelessWidget {
  const MarketAsync(
      {super.key,
      required this.value,
      required this.onRetry,
      required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T) builder;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue && !(value.hasError && !value.isLoading)) {
      return builder(value.requireValue);
    }
    if (value.isLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
    }
    return SingleChildScrollView(
      child: StateMessage(
        icon: Icons.cloud_off,
        message: apiErrorText(value.error!),
        actionLabel: context.texts.tryAgain,
        onAction: onRetry,
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.stars, {super.key, this.size = 16});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.texts.marketStarsLabel('$stars'),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 1; i <= 5; i++)
            Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size, color: Colors.amber),
        ]),
      );
}

/// A chosen value that opens its selection.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile(
      {super.key,
      required this.icon, required this.text, required this.onTap, this.onClear});

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return SurfaceCard(
      gap: 8,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(children: [
          const SizedBox(width: 12),
          Icon(icon, size: 20, color: colors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, color: colors.primaryText)),
          ),
          if (onClear == null)
            Icon(Icons.keyboard_arrow_down, color: colors.secondaryText)
          else
            IconButton(
                tooltip: context.texts.clear,
                icon: Icon(Icons.close, size: 18, color: colors.secondaryText),
                onPressed: onClear),
          if (onClear == null) const SizedBox(width: 12),
        ]),
      ),
    );
  }
}
