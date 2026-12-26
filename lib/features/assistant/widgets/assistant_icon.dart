import 'dart:math';

import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// The sign of Ask Agrivo: a dot with small leaves around it, like a sunflower.
/// White in the dark theme and black in the light one.
///
/// When it appears, and when the user comes back to the app, the leaves are
/// pushed out from the dot and pulled in, and then it spins.
class AssistantIcon extends StatefulWidget {
  const AssistantIcon({super.key, this.size = 28});

  final double size;

  @override
  State<AssistantIcon> createState() => _AssistantIconState();
}

class _AssistantIconState extends State<AssistantIcon>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3800));

  /// The part of the time before the spin.
  static const _pushTime = 0.28;

  /// How far the leaves are from their place, on the square of 48.
  late final _push = _spin.drive(TweenSequence([
    for (final (from, to, weight) in const [
      (0.0, 4.0, 11.0),
      (4.0, -2.5, 11.0),
      (-2.5, 0.0, 6.0),
    ])
      TweenSequenceItem(
          tween: Tween(begin: from, end: to)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: weight),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 72),
  ]));

  // Two turns, fast at first and then coming to rest
  late final _turns = _spin
      .drive(CurveTween(
          curve: const Interval(_pushTime, 1, curve: Curves.easeOutCubic)))
      .drive(Tween(begin: 0.0, end: 2.0));
  late final AppLifecycleListener _lifecycle;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: _start);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  void _start() {
    // Some people switch animations off in their phone
    if (MediaQuery.disableAnimationsOf(context)) return;
    _spin.forward(from: 0);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _turns,
        child: CustomPaint(
            size: Size.square(widget.size),
            // The text colour of the light theme is slightly see-through
            painter: _SunflowerPainter(
                appColorsOf(context).primaryText.withValues(alpha: 1), _push)),
      );
}

class _SunflowerPainter extends CustomPainter {
  const _SunflowerPainter(this.color, this.push) : super(repaint: push);

  final Color color;
  final Animation<double> push;

  static const _leaves = 12;

  /// Drawn on a square of 48.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    canvas.translate(24, 24);
    final paint = Paint()..color = color;
    canvas.drawCircle(Offset.zero, 6, paint);
    final leaf = (Path()
          ..moveTo(0, -9)
          ..cubicTo(-4.1, -13.4, -3.5, -19.2, 0, -23.5)
          ..cubicTo(3.5, -19.2, 4.1, -13.4, 0, -9)
          ..close())
        .shift(Offset(0, -push.value));
    for (var i = 0; i < _leaves; i++) {
      canvas.drawPath(leaf, paint);
      canvas.rotate(2 * pi / _leaves);
    }
  }

  @override
  bool shouldRepaint(_SunflowerPainter old) =>
      old.color != color || old.push != push;
}
