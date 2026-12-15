import 'package:flutter/material.dart';

/// Paints continuous edges across the independently virtualized rows of a group.
class GroupShadow extends StatelessWidget {
  const GroupShadow({
    super.key,
    required this.first,
    required this.last,
    required this.radius,
    required this.child,
  });

  final bool first, last;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GroupShadowPainter(first, last, radius),
    child: child,
  );
}

class _GroupShadowPainter extends CustomPainter {
  const _GroupShadowPainter(this.first, this.last, this.radius);

  final bool first, last;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    const bleed = 16.0;
    final plate = radius.toRRect(
      Rect.fromLTRB(
        0,
        first ? 0 : -bleed,
        size.width,
        size.height + (last ? 0 : bleed),
      ),
    );
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        -bleed,
        first ? -bleed : 0,
        size.width + bleed,
        size.height + (last ? bleed : 0),
      ),
    );
    canvas.drawRRect(
      plate.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x261B415D)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawRRect(
      plate.shift(const Offset(0, 1)),
      Paint()
        ..color = const Color(0x142A4357)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroupShadowPainter oldDelegate) =>
      first != oldDelegate.first ||
      last != oldDelegate.last ||
      radius != oldDelegate.radius;
}
