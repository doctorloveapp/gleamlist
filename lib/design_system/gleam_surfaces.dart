import 'package:flutter/material.dart';

import 'glass.dart';
import 'gleamlist_theme.dart';

class GleamSubpage extends StatelessWidget {
  const GleamSubpage({
    super.key,
    required this.title,
    required this.icon,
    required this.body,
    this.subtitle,
    this.floatingActionButton,
  });

  final String title;
  final IconData icon;
  final Widget body;
  final String? subtitle;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: floatingActionButton,
    body: GleamAurora(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  GlassPanel(
                    padding: const EdgeInsets.fromLTRB(6, 8, 14, 8),
                    child: Row(
                      children: [
                        const BackButton(),
                        GleamBadge(icon),
                        const SizedBox(width: 11),
                        Expanded(child: _Heading(title, subtitle: subtitle)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class GleamBadge extends StatelessWidget {
  const GleamBadge(this.icon, {super.key, this.tint = const Color(0xFFE7F2F9)});
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(13),
      ),
      child: SizedBox.square(
        dimension: 38,
        child: Icon(icon, size: 20, color: GleamStyle.of(context).action),
      ),
    ),
  );
}

class GleamTile extends StatelessWidget {
  const GleamTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.tint = const Color(0xFFE7F2F9),
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color tint;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    minTileHeight: 58,
    leading: leading ?? (icon == null ? null : GleamBadge(icon!, tint: tint)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: subtitle == null ? null : Text(subtitle!),
    selected: selected,
    selectedTileColor: const Color(0xFFDCEEF8),
    trailing:
        trailing ??
        (onTap == null
            ? null
            : Icon(
                selected ? Icons.check_rounded : Icons.chevron_right_rounded,
              )),
    onTap: onTap,
  );
}

class GleamCard extends StatelessWidget {
  const GleamCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 6),
    child: GlassPanel(blur: false, child: child),
  );
}

class GleamNotice extends StatelessWidget {
  const GleamNotice(this.message, {super.key, this.icon = Icons.info_outline});
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      child: GlassPanel(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GleamBadge(icon),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -.35,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: GleamStyle.of(context).secondary,
            ),
          ),
      ],
    ),
  );
}

Future<T?> showGleamSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x6B172238),
      constraints: const BoxConstraints(maxWidth: 620),
      builder: builder,
    );

class GleamModal extends StatelessWidget {
  const GleamModal({
    super.key,
    required this.content,
    this.title,
    this.icon,
    this.actions = const [],
    this.dialog = false,
  });

  final Widget content;
  final String? title;
  final IconData? icon;
  final List<Widget> actions;
  final bool dialog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = GleamStyle.of(context);
    final formTheme = theme.copyWith(
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: MediaQuery.highContrastOf(context)
            ? style.background
            : const Color(0xFFEFF5FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: style.outline.withValues(alpha: .64)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
    );
    final panel = GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Theme(
        data: formTheme,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title case final heading?) ...[
              Row(
                children: [
                  if (icon case final glyph?) ...[
                    GleamBadge(glyph),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: _Heading(heading)),
                ],
              ),
              const SizedBox(height: 14),
            ],
            Flexible(child: SingleChildScrollView(child: content)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 6,
                overflowSpacing: 4,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
    if (dialog) {
      return Dialog(
        backgroundColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: 460),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: panel,
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: panel,
      ),
    );
  }
}
