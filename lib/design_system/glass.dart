import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'gleamlist_theme.dart';

class GleamAurora extends StatelessWidget {
  const GleamAurora({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: ColoredBox(
            color: GleamStyle.of(context).background,
            child: MediaQuery.highContrastOf(context)
                ? null
                : const CustomPaint(painter: _AuroraPainter()),
          ),
        ),
      ),
      child,
    ],
  );
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    for (final (center, radius, color) in const [
      (Alignment(-1.02, -.94), .72, Color(0x63AEEAD8)),
      (Alignment(.99, -.64), .65, Color(0x56C4E1FA)),
      (Alignment(-1, .7), .48, Color(0x42FBE0C9)),
      (Alignment(.96, 1.15), .64, Color(0x65DDD7FA)),
    ]) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = RadialGradient(
            center: center,
            radius: radius,
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(bounds),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) => false;
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.blur = true,
  });
  final Widget child;
  final EdgeInsets padding;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final style = GleamStyle.of(context);
    final highContrast = MediaQuery.highContrastOf(context);
    const radius = BorderRadius.all(Radius.circular(GleamStyle.glassRadius));
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: highContrast ? style.strongGlass : style.glass,
        border: Border.all(
          color: highContrast ? style.outline : const Color(0xFFDCE7EE),
        ),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x241A4463),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0x151A4463),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: highContrast || !blur
            ? panel
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: panel,
              ),
      ),
    );
  }
}
