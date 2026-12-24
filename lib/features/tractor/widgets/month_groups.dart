import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:flutter/material.dart';

/// Lists [items] under a heading for each month, newest month first.
class MonthGroups<T> extends StatelessWidget {
  const MonthGroups({
    super.key,
    required this.items,
    required this.dateOf,
    required this.itemBuilder,
  });

  final List<T> items;
  final DateTime Function(T) dateOf;
  final Widget Function(T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime, List<T>>{};
    for (final item in items) {
      final date = dateOf(item);
      groups.putIfAbsent(DateTime(date.year, date.month), () => []).add(item);
    }
    final months = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final month in months) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
          child: Text('${monthNames[month.month - 1]} ${month.year}',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: appColorsOf(context).text)),
        ),
        for (final item in groups[month]!) itemBuilder(item),
      ],
    ]);
  }
}
