import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Green or red that can be read on the background of the current theme.
Color changeColor(BuildContext context, double change) {
  final colors = appColorsOf(context);
  if (change == 0) return colors.secondaryText;
  final dark = colors.card.computeLuminance() < 0.5;
  final color = change > 0 ? Colors.green : Colors.red;
  return dark ? color.shade300 : color.shade700;
}

/// Up or down since the market day before, with an arrow besides the colour.
class PriceChange extends StatelessWidget {
  const PriceChange(this.change, {super.key, this.percent});

  final double? change;
  final double? percent;

  @override
  Widget build(BuildContext context) {
    final change = this.change?.roundToDouble();
    if (change == null) return const SizedBox.shrink();
    final texts = context.texts;
    final amount = formatMoney(change.abs());
    final color = changeColor(context, change);
    final (icon, spoken) = change > 0
        ? (Icons.arrow_upward, texts.mandiUp(amount))
        : change < 0
            ? (Icons.arrow_downward, texts.mandiDown(amount))
            : (Icons.remove, texts.mandiSame);
    final part = percent?.abs().toStringAsFixed(1);
    final text = change == 0
        ? texts.mandiSame
        : part == null || part == '0.0'
            ? amount
            : '$amount ($part%)';
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(text,
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ),
        ]),
      ),
    );
  }
}
