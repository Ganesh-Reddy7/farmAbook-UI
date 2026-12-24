import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

typedef PieSlice = ({String label, double value, Color color});

/// Donut chart with its total in the middle and a bar per slice below.
/// Tapping a bar highlights its slice.
class LoanPieCard extends StatefulWidget {
  const LoanPieCard({
    super.key,
    required this.title,
    required this.totalLabel,
    required this.slices,
    required this.format,
  });

  final String title;
  final String totalLabel;
  final List<PieSlice> slices;
  final String Function(double value) format;

  @override
  State<LoanPieCard> createState() => _LoanPieCardState();
}

class _LoanPieCardState extends State<LoanPieCard> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final looksDark = Theme.of(context).brightness != Brightness.dark;
    final total = widget.slices.fold<double>(0, (sum, s) => sum + s.value);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: looksDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: looksDark
                ? Colors.white.withValues(alpha: 0.08)
                : colors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.title,
            style: TextStyle(
                color: colors.primaryText,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 36),
        SizedBox(
          height: 170,
          child: Stack(alignment: Alignment.center, children: [
            PieChart(PieChartData(
              centerSpaceRadius: 55,
              sectionsSpace: 3,
              borderData: FlBorderData(show: false),
              sections: [
                if (total == 0)
                  PieChartSectionData(
                      value: 1, title: '', radius: 46, color: colors.border),
                if (total > 0)
                  for (final (index, slice) in widget.slices.indexed)
                    PieChartSectionData(
                      value: slice.value,
                      title: '',
                      radius: _selected == index ? 56 : 46,
                      color: _selected == null || _selected == index
                          ? slice.color
                          : slice.color.withValues(alpha: 0.45),
                    ),
              ],
            )),
            SizedBox(
              width: 96,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.totalLabel,
                    style:
                        TextStyle(color: colors.secondaryText, fontSize: 12)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(widget.format(total),
                      style: TextStyle(
                          color: colors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 26),
        for (final (index, slice) in widget.slices.indexed)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(
                () => _selected = _selected == index ? null : index),
            child: _legend(slice, total, selected: _selected == index),
          ),
      ]),
    );
  }

  Widget _legend(PieSlice slice, double total, {required bool selected}) {
    final colors = appColorsOf(context);
    final share = total == 0 ? 0.0 : slice.value / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(Icons.circle, size: 10, color: slice.color),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(slice.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: selected ? colors.primaryText : colors.secondaryText,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: LinearProgressIndicator(
            value: share,
            minHeight: selected ? 12 : 10,
            borderRadius: BorderRadius.circular(6),
            color: slice.color,
            backgroundColor: Colors.grey.withValues(alpha: 0.25),
          ),
        ),
        const SizedBox(width: 10),
        Text('${(share * 100).round()}%',
            style: TextStyle(color: colors.secondaryText, fontSize: 12)),
        const SizedBox(width: 10),
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(widget.format(slice.value),
                style: TextStyle(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ),
      ]),
    );
  }
}
