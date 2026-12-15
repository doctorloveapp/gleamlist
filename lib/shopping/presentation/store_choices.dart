import 'package:flutter/material.dart';

import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../../settings/presentation/store_logo.dart';

class StoreChoices extends StatelessWidget {
  const StoreChoices({
    super.key,
    required this.stores,
    required this.selected,
    required this.onAssign,
  });
  final List<Store> stores;
  final String? selected;
  final ValueChanged<String?> onAssign;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ordered = [
      ...stores.where((store) => store.id == selected),
      ...stores.where((store) => store.id != selected),
    ];
    return LayoutBuilder(
      builder: (_, constraints) {
        final slots = (constraints.maxWidth / 48).floor().clamp(1, 4);
        final overflow = ordered.length > slots;
        final visible = ordered.take(
          overflow ? (slots - 1).clamp(1, 3) : slots,
        );
        return Wrap(
          children: [
            for (final store in visible)
              IconButton(
                key: ValueKey(store.id),
                isSelected: store.id == selected,
                tooltip: store.id == selected
                    ? strings.removeStoreAssignment(store.name)
                    : strings.storeAssignment(store.name),
                style: IconButton.styleFrom(minimumSize: const Size.square(48)),
                icon: StoreLogo(store: store, size: 28),
                selectedIcon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    StoreLogo(store: store, size: 28),
                    const Positioned(
                      right: -3,
                      bottom: -3,
                      child: Icon(Icons.check_circle, size: 18),
                    ),
                  ],
                ),
                onPressed: () =>
                    onAssign(store.id == selected ? null : store.id),
              ),
            if (overflow)
              IconButton(
                tooltip: strings.chooseStore,
                icon: const Icon(Icons.more_horiz),
                onPressed: () => showGleamSheet<void>(
                  context,
                  (sheet) => GleamModal(
                    title: strings.chooseStore,
                    icon: Icons.storefront_outlined,
                    content: Column(
                      children: [
                        GleamTile(
                          title: strings.noStore,
                          icon: Icons.link_off,
                          onTap: () {
                            Navigator.pop(sheet);
                            onAssign(null);
                          },
                        ),
                        for (final store in stores)
                          GleamTile(
                            leading: StoreLogo(store: store),
                            title: store.name,
                            selected: store.id == selected,
                            onTap: () {
                              Navigator.pop(sheet);
                              onAssign(store.id == selected ? null : store.id);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
