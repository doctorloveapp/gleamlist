import 'package:flutter/material.dart';

import '../../design_system/glass.dart';
import '../../design_system/gleamlist_theme.dart';
import '../../l10n/generated/app_localizations.dart';

class ShoppingHeader extends StatelessWidget {
  const ShoppingHeader({super.key, required this.onSettings});
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final style = GleamStyle.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GlassPanel(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            const GleamLogo(size: 42),
            const SizedBox(width: 11),
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.appName,
                      style: text.headlineSmall?.copyWith(
                        color: style.ink,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.7,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      strings.shoppingTitle,
                      style: text.labelMedium?.copyWith(
                        color: style.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: strings.settingsTitle,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFEAF2F8),
                foregroundColor: style.action,
                minimumSize: const Size.square(48),
              ),
              onPressed: onSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

class GleamLogo extends StatelessWidget {
  const GleamLogo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/gleamlist_mark.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round().clamp(
      1,
      192,
    ),
  );
}

class ShoppingDock extends StatelessWidget {
  const ShoppingDock({super.key, required this.actions, this.undo});
  final List<Widget> actions;
  final Widget? undo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 7, 16, 9),
    child: GlassPanel(
      padding: const EdgeInsets.all(7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 6.0;
              final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
              Widget strip(List<Widget> buttons) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (final button in buttons) Expanded(child: button),
                  ],
                ),
              );
              return largeText &&
                      constraints.maxWidth < 440 &&
                      actions.length == 3
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [actions.first, strip(actions.sublist(1))],
                    )
                  : strip(actions);
            },
          ),
          ?undo,
        ],
      ),
    ),
  );
}

class ShoppingEmpty extends StatelessWidget {
  const ShoppingEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final style = GleamStyle.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFDCEAEF)),
                gradient: const LinearGradient(
                  colors: [Color(0xFFE6F6F1), Color(0xFFE8F1FA)],
                ),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 37,
                color: style.action,
              ),
            ),
            const SizedBox(height: 19),
            Text(
              AppLocalizations.of(context).shoppingEmpty,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: style.ink,
                fontWeight: FontWeight.w600,
                letterSpacing: -.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
