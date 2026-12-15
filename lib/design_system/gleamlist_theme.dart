import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../shopping/domain/department.dart';

@immutable
class GleamStyle extends ThemeExtension<GleamStyle> {
  const GleamStyle({
    this.background = const Color(0xFFFCFDFF),
    this.ink = const Color(0xFF172238),
    this.secondary = const Color(0xFF465369),
    this.action = const Color(0xFF12598C),
    this.glass = const Color(0xE0FFFFFF),
    this.strongGlass = const Color(0xFFFCFDFF),
    this.outline = const Color(0xFF64778C),
    this.motion = const Duration(milliseconds: 180),
  });

  final Color background, ink, secondary, action, glass, strongGlass, outline;
  final Duration motion;
  static const groupRadius = 16.0;
  static const glassRadius = 24.0;

  static GleamStyle of(BuildContext context) =>
      Theme.of(context).extension<GleamStyle>() ?? const GleamStyle();

  Color department(DepartmentId id) => Color(departmentColors[id.index]);

  @override
  GleamStyle copyWith({
    Color? background,
    Color? ink,
    Color? secondary,
    Color? action,
    Color? glass,
    Color? strongGlass,
    Color? outline,
    Duration? motion,
  }) => GleamStyle(
    background: background ?? this.background,
    ink: ink ?? this.ink,
    secondary: secondary ?? this.secondary,
    action: action ?? this.action,
    glass: glass ?? this.glass,
    strongGlass: strongGlass ?? this.strongGlass,
    outline: outline ?? this.outline,
    motion: motion ?? this.motion,
  );

  @override
  GleamStyle lerp(GleamStyle? other, double t) => other == null
      ? this
      : GleamStyle(
          background: Color.lerp(background, other.background, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          secondary: Color.lerp(secondary, other.secondary, t)!,
          action: Color.lerp(action, other.action, t)!,
          glass: Color.lerp(glass, other.glass, t)!,
          strongGlass: Color.lerp(strongGlass, other.strongGlass, t)!,
          outline: Color.lerp(outline, other.outline, t)!,
          motion: Duration(
            microseconds:
                (motion.inMicroseconds +
                        (other.motion.inMicroseconds - motion.inMicroseconds) *
                            t)
                    .round(),
          ),
        );
}

ThemeData gleamlistLightTheme() {
  const gleam = GleamStyle();
  final scheme = ColorScheme.fromSeed(seedColor: gleam.action).copyWith(
    primary: gleam.action,
    onSurface: gleam.ink,
    onSurfaceVariant: gleam.secondary,
    surface: gleam.background,
    outline: gleam.outline,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: gleam.background,
    fontFamily: 'Gleamlist Sans',
    useMaterial3: true,
    extensions: const [gleam],
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: gleam.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: gleam.ink,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
    listTileTheme: const ListTileThemeData(minTileHeight: 48),
    dividerTheme: DividerThemeData(color: gleam.outline.withValues(alpha: .24)),
    checkboxTheme: CheckboxThemeData(
      side: BorderSide(color: gleam.outline, width: 1.7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
  );
}
