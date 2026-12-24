import 'package:flutter/material.dart';

import 'auth_widgets.dart';

/// Logo and app name over crop rows that run to the horizon.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    // Leaves room for the whole form on small phones
    final height =
        (MediaQuery.sizeOf(context).height * 0.25).clamp(120.0, 208.0);
    return SizedBox(
      height: height + top,
      child: CustomPaint(
        painter: const _FieldPainter(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, top + height * 0.12, 24, 0),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 432),
              child: const Align(
                alignment: Alignment.topLeft,
                child: Row(
                  children: [
                    _Logo(),
                    SizedBox(width: 14),
                    Text('FarmAbook',
                        style: TextStyle(
                            fontSize: 22,
                            letterSpacing: -0.2,
                            fontWeight: FontWeight.w700,
                            color: AuthColors.text)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      // The image has a wide empty margin, so zoom in on the drawing
      child: Transform.scale(
        scale: 1.25,
        child: Image.asset(
          'assets/icon/Upgraded_Icon.png',
          width: 56,
          height: 56,
          cacheWidth: 256,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  const _FieldPainter();

  static const _rows = 13;

  @override
  void paint(Canvas canvas, Size size) {
    final horizon = size.height * 0.6;
    final vanishing = Offset(size.width * 0.7, horizon);
    final sky = Rect.fromLTWH(0, 0, size.width, horizon);
    final field =
        Rect.fromLTWH(0, horizon, size.width, size.height - horizon);

    canvas.drawRect(
        sky,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B2019), Color(0xFF24503A)],
          ).createShader(sky));

    canvas.save();
    canvas.clipRect(field);
    canvas.drawRect(field, Paint()..color = const Color(0xFF1B3F2A));
    final row = Paint()..color = const Color(0xFF356B35);
    final spread = size.width * 3;
    final step = spread / _rows;
    for (var i = 0; i < _rows; i++) {
      final x = vanishing.dx - spread / 2 + i * step;
      canvas.drawPath(
          Path()
            ..moveTo(vanishing.dx, vanishing.dy)
            ..lineTo(x, size.height)
            ..lineTo(x + step * 0.5, size.height)
            ..close(),
          row);
    }
    // Blend the field into the page below
    canvas.drawRect(
        field,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AuthColors.background.withValues(alpha: 0),
              AuthColors.background,
            ],
          ).createShader(field));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
