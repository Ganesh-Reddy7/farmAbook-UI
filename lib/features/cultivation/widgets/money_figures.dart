import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// A bordered row of labelled amounts.
class MoneyFigures extends StatelessWidget {
  const MoneyFigures({super.key, required this.figures});

  /// Label, value and colour of each figure.
  final List<(String, String, Color)> figures;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(children: [
        for (final (label, value, color) in figures)
          Expanded(
            child: Column(children: [
              Text(label,
                  style: TextStyle(fontSize: 12, color: colors.secondaryText)),
              const SizedBox(height: 2),
              FittedBox(
                child: Text(value,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
            ]),
          ),
      ]),
    );
  }
}
