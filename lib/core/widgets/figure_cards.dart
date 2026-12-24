import 'package:flutter/material.dart';

import 'form_widgets.dart';
import 'surface_card.dart';

typedef Figure = ({
  String title,
  String value,
  IconData icon,
  Color color,
  VoidCallback? onTap,
});

/// Single-line cards in one row that scrolls sideways. Used for the main
/// totals above the tabs.
class FigureCards extends StatelessWidget {
  const FigureCards({super.key, required this.figures, this.startGap = 16});

  final List<Figure> figures;

  /// Space before the first card. Cards fade out while they scroll through it.
  final double startGap;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Colors.transparent, Colors.black],
      ).createShader(Rect.fromLTWH(0, 0, startGap, bounds.height)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: startGap, right: 16),
        child: Row(children: [
          for (final (index, figure) in figures.indexed) ...[
            if (index > 0) const SizedBox(width: 10),
            _FigureCard(figure),
          ],
        ]),
      ),
    );
  }
}

class _FigureCard extends StatelessWidget {
  const _FigureCard(this.figure);

  final Figure figure;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: figure.onTap != null,
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        onTap: figure.onTap,
        tint: figure.color,
        gap: 8,
        child: Row(children: [
          Icon(figure.icon, size: 18, color: figure.color),
          const SizedBox(width: 6),
          Text(figure.title,
              style: TextStyle(
                  fontSize: 13, color: appColorsOf(context).secondaryText)),
          const SizedBox(width: 10),
          Text(figure.value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: figure.color)),
        ]),
      ),
    );
  }
}
