import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';


/// Share of each crop in a total, largest first. Shows nothing for one crop.
class CropShares extends StatelessWidget {
  const CropShares({
    super.key,
    required this.title,
    required this.color,
    required this.amounts,
  });

  final String title;
  final Color color;

  /// Crop name and amount of every entry; a crop can appear more than once.
  final List<(String?, double)> amounts;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final byCrop = <String, double>{};
    for (final (name, amount) in amounts) {
      final crop = name ?? context.texts.noCrop;
      byCrop[crop] = (byCrop[crop] ?? 0) + amount;
    }
    final total = byCrop.values.fold<double>(0, (sum, value) => sum + value);
    if (byCrop.length < 2 || total <= 0) return const SizedBox.shrink();

    final largestFirst = byCrop.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final style = TextStyle(fontSize: 13, color: colors.primaryText);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
          for (final entry in largestFirst) ...[
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
              Text(entry.key, style: style),
              Text(
                  '${formatMoney(entry.value)} · '
                  '${(entry.value / total * 100).round()}%',
                  style: style),
            ]),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: entry.value / total,
              color: color,
              backgroundColor: colors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ],
      ),
    );
  }
}
