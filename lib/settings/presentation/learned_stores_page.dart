import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../../persistence/drift_store_learning.dart';
import 'store_logo.dart';

class LearnedStoresPage extends ConsumerWidget {
  const LearnedStoresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final learning = ref.read(storeRepositoryProvider).learning;
    final stores = ref.watch(storesProvider).valueOrNull ?? const <Store>[];
    final names = {for (final store in stores) store.id: store.name};
    Future<void> change(Future<void> Function() action) async {
      try {
        await action();
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.storeError)));
        }
      }
    }

    return GleamSubpage(
      title: strings.learnedStores,
      icon: Icons.history,
      body: ref
          .watch(learnedAssociationsProvider)
          .when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.settingsLoading,
              ),
            ),
            error: (_, _) =>
                GleamNotice(strings.storeError, icon: Icons.error_outline),
            data: (rows) {
              if (rows.isEmpty) {
                return GleamNotice(strings.noAssociations, icon: Icons.history);
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(2, 4, 2, 18),
                itemCount: rows.length + 1,
                itemBuilder: (_, index) {
                  if (index == rows.length) {
                    return GleamCard(
                      child: GleamTile(
                        icon: Icons.restart_alt_rounded,
                        title: strings.resetAllAssociations,
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (dialog) => GleamModal(
                              dialog: true,
                              title: strings.resetAllPrompt,
                              icon: Icons.restart_alt_rounded,
                              content: const SizedBox.shrink(),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog),
                                  child: Text(strings.cancel),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog, true),
                                  child: Text(strings.resetAllAssociations),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && context.mounted) {
                            await change(learning.reset);
                          }
                        },
                      ),
                    );
                  }
                  final row = rows[index];
                  final destination =
                      names[row.suggested] ?? strings.unreliableAssociation;
                  return GleamCard(
                    child: GleamTile(
                      icon: row.pinned == null
                          ? Icons.auto_awesome_outlined
                          : Icons.push_pin_outlined,
                      title: row.key,
                      subtitle: [
                        destination,
                        if (row.pinned != null) strings.pinnedStore,
                        strings.associationVotes(
                          row.supportingVotes,
                          row.votes,
                        ),
                      ].join('\n'),
                      onTap: () =>
                          _edit(context, row, stores, learning, change),
                    ),
                  );
                },
              );
            },
          ),
    );
  }

  void _edit(
    BuildContext context,
    LearnedAssociation row,
    List<Store> stores,
    DriftStoreLearning learning,
    Future<void> Function(Future<void> Function()) change,
  ) {
    final strings = AppLocalizations.of(context);
    showGleamSheet<void>(
      context,
      (sheet) => GleamModal(
        title: row.key,
        icon: Icons.storefront_outlined,
        content: Column(
          children: [
            for (final store in stores)
              GleamTile(
                leading: StoreLogo(store: store),
                title: store.name,
                selected: row.pinned == store.id,
                onTap: () {
                  Navigator.pop(sheet);
                  change(() => learning.pin(row.locale, row.key, store.id));
                },
              ),
            if (row.pinned != null)
              GleamTile(
                icon: Icons.link_off,
                title: strings.noPinnedStore,
                onTap: () {
                  Navigator.pop(sheet);
                  change(() => learning.pin(row.locale, row.key, null));
                },
              ),
            GleamTile(
              icon: Icons.restart_alt_rounded,
              title: strings.resetAssociation,
              onTap: () {
                Navigator.pop(sheet);
                change(() => learning.reset(locale: row.locale, key: row.key));
              },
            ),
          ],
        ),
      ),
    );
  }
}
