import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/dock_action.dart';
import '../../design_system/glass.dart';
import '../../design_system/gleamlist_theme.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../../persistence/drift_shopping_repository.dart';
import '../../pdf/share_shopping_pdf_button.dart';
import '../../ocr/presentation/shopping_import_controls.dart';
import '../domain/shopping_list_projection.dart';
import 'product_editor.dart';
import 'purchase_history_page.dart';
import 'shopping_chrome.dart';
import 'shopping_row.dart';
import '../../settings/presentation/store_logo.dart';

class ShoppingPage extends ConsumerStatefulWidget {
  const ShoppingPage({
    super.key,
    required this.settings,
    this.enableScreenshotImport = true,
  });

  final Widget settings;
  final bool enableScreenshotImport;

  @override
  ConsumerState<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends ConsumerState<ShoppingPage> {
  String? _announcement;
  late final AppLifecycleListener _lifecycle;
  Timer? _undoTimer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshHistory);
    _refreshHistory();
  }

  void _refreshHistory() => unawaited(
    _mutate(ref.read(shoppingRepositoryProvider).refreshPurchaseHistory()),
  );

  @override
  void dispose() {
    _undoTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _offerUndo() {
    _undoTimer?.cancel();
    setState(() {
      _undoTimer = Timer(const Duration(seconds: 5), () {
        setState(() => _undoTimer = null);
      });
    });
  }

  Future<void> _mutate(Future<void> action, {String? announcement}) async {
    try {
      await action;
      if (mounted && announcement != null) {
        setState(() => _announcement = announcement);
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).shoppingError)),
        );
      }
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    ShoppingItem? item,
    List<Store> stores = const [],
  }) async {
    final repository = ref.read(shoppingRepositoryProvider);
    final result = await showGleamSheet<ProductWrite>(
      context,
      (_) => ProductEditor(
        repository: repository,
        onRemoved: _offerUndo,
        item: item,
        stores: stores,
      ),
    );
    if (!context.mounted || result == null || result == ProductWrite.added) {
      return;
    }
    final strings = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.textScalerOf(context).scale(14) > 20 ? 174 : 104,
          ),
          content: Text(
            result == ProductWrite.updated
                ? strings.productCompleted
                : strings.productAlreadyInList,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final state = ref.watch(shoppingListProvider);
    return Scaffold(
      body: GleamAurora(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  ShoppingHeader(
                    onSettings: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(builder: (_) => widget.settings),
                    ),
                  ),
                  Expanded(
                    child: state.when(
                      loading: () => Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: strings.shoppingLoading,
                        ),
                      ),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () => ref.invalidate(shoppingListProvider),
                          child: Text(strings.shoppingError),
                        ),
                      ),
                      data: (list) => _buildList(context, ref, list),
                    ),
                  ),
                  if (state.valueOrNull?.history.isNotEmpty == true)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GleamCard(
                        child: GleamTile(
                          icon: Icons.receipt_long_outlined,
                          title: strings.purchaseHistory,
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const PurchaseHistoryPage(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ShoppingDock(
                    actions: [
                      DockAction(
                        onPressed: state.hasValue
                            ? () => _edit(context, ref)
                            : null,
                        primary: true,
                        icon: const Icon(Icons.add),
                        label: strings.addProduct,
                      ),
                      if (widget.enableScreenshotImport)
                        ImportScreenshotsButton(enabled: state.hasValue),
                      ShareShoppingPdfButton(enabled: state.hasValue),
                    ],
                    undo:
                        _undoTimer != null && state.valueOrNull?.canUndo == true
                        ? TextButton(
                            onPressed: () => _mutate(
                              ref
                                  .read(shoppingRepositoryProvider)
                                  .undoRemoval(),
                            ),
                            child: Text(strings.undoRemoval),
                          )
                        : null,
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                child: Semantics(
                  liveRegion: true,
                  label: _announcement,
                  child: const SizedBox.square(dimension: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    ShoppingListProjection list,
  ) {
    final strings = AppLocalizations.of(context);
    if (list.active.isEmpty && list.purchased.isEmpty) {
      return const ShoppingEmpty();
    }
    final stores = {for (final store in list.stores) store.id: store};
    final style = GleamStyle.of(context);
    final entries = <Object>[
      if (widget.enableScreenshotImport) const ImportWarnings(),
    ];
    for (final (index, item) in list.active.indexed) {
      if (stores[item.storeId] case final store?) {
        if (index == 0 || list.active[index - 1].storeId != store.id) {
          entries.add(store);
        }
      }
      entries.add((
        item: item,
        first: list.startsBlock(list.active, index),
        last: list.endsBlock(list.active, index),
      ));
    }
    if (list.purchased.isNotEmpty) entries.add(strings.purchased);
    for (final (index, item) in list.purchased.indexed) {
      entries.add((
        item: item,
        first: list.startsBlock(list.purchased, index),
        last: list.endsBlock(list.purchased, index),
      ));
    }
    final indices = <String, int>{
      for (final (index, entry) in entries.indexed)
        if (entry case _ProductRowData(:final item)) item.id: index,
    };
    return ListView.builder(
      findChildIndexCallback: (key) =>
          key is ValueKey<String> ? indices[key.value] : null,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      itemCount: entries.length,
      itemBuilder: (_, index) {
        final entry = entries[index];
        if (entry is ImportWarnings) return entry;
        if (entry is Store) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
            child: Semantics(
              header: true,
              child: Row(
                children: [
                  StoreLogo(store: entry, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: style.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: style.outline.withValues(alpha: .35)),
                  ),
                ],
              ),
            ),
          );
        }
        if (entry is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(7, 18, 7, 8),
            child: Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: style.secondary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: style.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final (:item, :first, :last) = entry as _ProductRowData;
        return ShoppingRow(
          key: ValueKey(item.id),
          item: item,
          first: first,
          last: last,
          stores: list.stores,
          assignedStoreName: stores[item.storeId]?.name,
          onAssign: (id) => _mutate(
            ref.read(shoppingRepositoryProvider).assignStore(item.id, id),
            announcement: switch (stores[id]) {
              final store? => strings.shoppingStoreChanged(
                item.name,
                store.name,
              ),
              null => strings.shoppingStoreCleared(item.name),
            },
          ),
          onEdit: () => _edit(context, ref, item: item, stores: list.stores),
          onCheck: (value) => _mutate(
            ref.read(shoppingRepositoryProvider).setPurchased(item.id, value),
            announcement: value
                ? strings.shoppingPurchasedAnnouncement(item.name)
                : strings.shoppingNeededAnnouncement(item.name),
          ),
        );
      },
    );
  }
}

typedef _ProductRowData = ({ShoppingItem item, bool first, bool last});
