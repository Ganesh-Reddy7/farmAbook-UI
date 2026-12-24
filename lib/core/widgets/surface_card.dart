import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Outlined, rounded box used for everything listed on the dashboard tabs.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.tint,
    this.gap = 10,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Shades the box lightly in this colour.
  final Color? tint;

  /// Space below the box.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    final radius = BorderRadius.circular(14);
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: appColorsOf(context).border),
            gradient: tint == null
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tint.withValues(alpha: 0.15),
                      tint.withValues(alpha: 0.03),
                    ],
                  ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(text,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: appColorsOf(context).primaryText)),
      ),
    );
  }
}
