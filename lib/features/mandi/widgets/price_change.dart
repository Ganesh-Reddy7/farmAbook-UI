import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Up or down since the market day before, with an arrow besides the colour.
class PriceChange extends StatelessWidget {
  const PriceChange(this.change, {super.key});

  final double? change;

  @override
  Widget build(BuildContext context) {
    final change = this.change?.roundToDouble();
    if (change == null) return const SizedBox.shrink();
    final texts = context.texts;
    final amount = formatMoney(change.abs());
    final (color, icon, text) = change > 0
        ? (Colors.green, Icons.arrow_upward, texts.mandiUp(amount))
        : change < 0
            ? (Colors.redAccent, Icons.arrow_downward, texts.mandiDown(amount))
            : (
                appColorsOf(context).secondaryText,
                Icons.remove,
                texts.mandiSame
              );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 3),
      Flexible(child: Text(text, style: TextStyle(fontSize: 13, color: color))),
    ]);
  }
}
