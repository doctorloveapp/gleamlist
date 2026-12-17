import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../classification/shopping_lexicon.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/store_logo.dart';
import 'shopping_labels.dart';

class PurchaseHistoryPage extends ConsumerStatefulWidget {
  const PurchaseHistoryPage({super.key});

  @override
  ConsumerState<PurchaseHistoryPage> createState() =>
      _PurchaseHistoryPageState();
}

class _PurchaseHistoryPageState extends ConsumerState<PurchaseHistoryPage> {
  final _selected = <String>{};
  bool _busy = false;

  Future<void> _apply(Set<String> ids, {required bool delete}) async {
    final strings = AppLocalizations.of(context);
    if (delete) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => GleamModal(
          dialog: true,
          title: strings.purchaseHistoryDeleteTitle,
          icon: Icons.delete_outline_rounded,
          content: Text(strings.purchaseHistoryDeleteMessage(ids.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.remove),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _busy = true);
    final repository = ref.read(shoppingRepositoryProvider);
    try {
      if (delete) {
        await repository.deleteHistory(ids);
      } else {
        await repository.importHistory(ids);
      }
      _selected.removeAll(ids);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.shoppingError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return GleamSubpage(
      title: strings.purchaseHistory,
      icon: Icons.receipt_long_outlined,
      body: ref
          .watch(shoppingListProvider)
          .when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.shoppingLoading,
              ),
            ),
            error: (_, _) => GleamNotice(strings.shoppingError),
            data: (list) {
              if (list.history.isEmpty) {
                return GleamNotice(strings.purchaseHistoryEmpty);
              }
              final stores = {for (final store in list.stores) store.id: store};
              final date = DateFormat.yMMMd(strings.localeName).add_Hm();
              final selection = {
                for (final item in list.history)
                  if (_selected.contains(item.id)) item.id,
              };
              final canAct = selection.isNotEmpty && !_busy;
              final allSelected = selection.length == list.history.length;
              return Column(
                children: [
                  GleamCard(
                    child: CheckboxListTile(
                      tristate: true,
                      value: selection.isEmpty
                          ? false
                          : (allSelected ? true : null),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(strings.purchaseHistorySelectAll),
                      onChanged: _busy
                          ? null
                          : (_) => setState(() {
                              if (allSelected) {
                                _selected.removeAll(selection);
                              } else {
                                _selected.addAll(
                                  list.history.map((item) => item.id),
                                );
                              }
                            }),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      itemCount: list.history.length,
                      itemBuilder: (_, index) {
                        final item = list.history[index];
                        final store = stores[item.storeId];
                        final unit = item.unitId;
                        final quantity =
                            strings.quantityLabel(item) ??
                            (unit == null
                                ? null
                                : strings.unitName(
                                    ShoppingUnit.values.byName(unit),
                                  ));
                        final details = [
                          ?quantity,
                          ?store?.name,
                          if (item.purchasedAt case final purchased?)
                            date.format(purchased.toLocal()),
                        ];
                        return GleamCard(
                          child: CheckboxListTile(
                            key: ValueKey(item.id),
                            value: selection.contains(item.id),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: details.isEmpty
                                ? null
                                : Text(details.join(' · ')),
                            secondary: store == null
                                ? null
                                : StoreLogo(store: store),
                            onChanged: _busy
                                ? null
                                : (selected) => setState(() {
                                    if (selected == true) {
                                      _selected.add(item.id);
                                    } else {
                                      _selected.remove(item.id);
                                    }
                                  }),
                          ),
                        );
                      },
                    ),
                  ),
                  GleamCard(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: OverflowBar(
                        alignment: MainAxisAlignment.end,
                        spacing: 8,
                        overflowSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: canAct
                                ? () => _apply(selection, delete: true)
                                : null,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(strings.remove),
                          ),
                          FilledButton.icon(
                            onPressed: canAct
                                ? () => _apply(selection, delete: false)
                                : null,
                            icon: const Icon(Icons.playlist_add_rounded),
                            label: Text(strings.purchaseHistoryImport),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }
}
