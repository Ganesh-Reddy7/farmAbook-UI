import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

typedef LoanStat = ({String title, String value, IconData icon, Color color});

/// Tinted cards with an icon, two in a row. With an odd number the first one
/// takes the full width.
class LoanStatCards extends StatelessWidget {
  const LoanStatCards({super.key, required this.stats});

  final List<LoanStat> stats;

  @override
  Widget build(BuildContext context) {
    final wide = stats.length % 2;
    return Column(children: [
      if (wide == 1) _StatCard(stats.first),
      for (var i = wide; i < stats.length; i += 2)
        Row(children: [
          Expanded(child: _StatCard(stats[i])),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(stats[i + 1])),
        ]),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.stat);

  final LoanStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            stat.color.withValues(alpha: 0.12),
            stat.color.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: stat.color.withValues(alpha: 0.25)),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: stat.color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(stat.icon, color: stat.color, size: 26),
        ),
        const SizedBox(height: 8),
        Text(stat.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: colors.secondaryText)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(stat.value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.primaryText)),
        ),
      ]),
    );
  }
}
