import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Lowest and highest price with a dot where [price] lies between them.
class PriceRange extends StatelessWidget {
  const PriceRange(
      {super.key,
      required this.low,
      required this.price,
      required this.high,
      this.labels = false});

  final double low;
  final double price;
  final double high;

  /// Writes "Lowest" and "Highest" above the prices.
  final bool labels;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final small = TextStyle(fontSize: 12, color: colors.secondaryText);
    final strong = TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600, color: colors.primaryText);
    final part =
        high > low ? ((price - low) / (high - low)).clamp(0.0, 1.0) : 0.5;
    final bar = SizedBox(
      height: 12,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          height: 5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: LinearGradient(colors: [
              colors.accent.withValues(alpha: 0.18),
              colors.accent.withValues(alpha: 0.75),
            ]),
          ),
        ),
        Align(
          alignment: Alignment(part * 2 - 1, 0),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent,
              border: Border.all(color: colors.card, width: 2),
            ),
          ),
        ),
      ]),
    );
    if (!labels) {
      return MergeSemantics(
        child: Row(children: [
          Text(formatMoney(low), style: small),
          const SizedBox(width: 8),
          Expanded(child: bar),
          const SizedBox(width: 8),
          Text(formatMoney(high), style: small),
        ]),
      );
    }
    return MergeSemantics(
      child: Column(children: [
        bar,
        const SizedBox(height: 4),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(texts.mandiLowest, style: small),
              Text(formatMoney(low), style: strong),
            ]),
          ),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(texts.mandiHighest, style: small),
              Text(formatMoney(high), style: strong),
            ]),
          ),
        ]),
      ]),
    );
  }
}
