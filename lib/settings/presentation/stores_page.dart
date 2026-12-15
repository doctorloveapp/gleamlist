import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../../persistence/drift_store_repository.dart';
import 'store_logo.dart';

class StoresPage extends ConsumerWidget {
  const StoresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final repository = ref.read(storeRepositoryProvider);
    void edit([Store? store]) => showDialog<void>(
      context: context,
      builder: (_) => _StoreEditor(repository: repository, store: store),
    );
    Future<void> move(String id, int position) async {
      try {
        await repository.move(id, position);
      } on Exception {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.storeError)));
        }
      }
    }

    return GleamSubpage(
      title: strings.stores,
      icon: Icons.storefront_outlined,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        tooltip: strings.addStore,
        onPressed: edit,
        child: const Icon(Icons.add),
      ),
      body: ref
          .watch(storesProvider)
          .when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.settingsLoading,
              ),
            ),
            error: (_, _) =>
                GleamNotice(strings.storeError, icon: Icons.error_outline),
            data: (stores) {
              if (stores.isEmpty) {
                return GleamNotice(
                  strings.noStores,
                  icon: Icons.storefront_outlined,
                );
              }
              return ReorderableListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                buildDefaultDragHandles: false,
                itemCount: stores.length,
                onReorder: (old, next) =>
                    move(stores[old].id, next > old ? next - 1 : next),
                itemBuilder: (_, index) {
                  final store = stores[index];
                  return GleamCard(
                    key: ValueKey(store.id),
                    child: GleamTile(
                      leading: StoreLogo(store: store),
                      title: store.name,
                      onTap: () => edit(store),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: strings.moveUp,
                            icon: const Icon(Icons.arrow_upward),
                            onPressed: index == 0
                                ? null
                                : () => move(store.id, index - 1),
                          ),
                          IconButton(
                            tooltip: strings.moveDown,
                            icon: const Icon(Icons.arrow_downward),
                            onPressed: index + 1 == stores.length
                                ? null
                                : () => move(store.id, index + 1),
                          ),
                          ReorderableDragStartListener(
                            index: index,
                            child: const SizedBox.square(
                              dimension: 48,
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}

class _StoreEditor extends StatefulWidget {
  const _StoreEditor({required this.repository, this.store});
  final DriftStoreRepository repository;
  final Store? store;

  @override
  State<_StoreEditor> createState() => _StoreEditorState();
}

class _StoreEditorState extends State<_StoreEditor> {
  late final _name = TextEditingController(text: widget.store?.name);
  late Uint8List? _logo = widget.store?.logo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String error) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final strings = AppLocalizations.of(context);
    try {
      await action();
    } on DuplicateStoreName {
      if (mounted) setState(() => _error = strings.duplicateStore);
    } on Exception {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final existing = widget.store;
    return GleamModal(
      dialog: true,
      icon: Icons.storefront_outlined,
      title: existing == null ? strings.addStore : strings.editStore,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            enabled: !_busy,
            decoration: InputDecoration(labelText: strings.storeName),
          ),
          if (_logo case final logo?)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Image.memory(
                logo,
                width: 64,
                height: 64,
                fit: BoxFit.contain,
              ),
            ),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    final file = await openFile(
                      acceptedTypeGroups: const [
                        XTypeGroup(mimeTypes: ['image/*']),
                      ],
                    );
                    if (file == null) return;
                    if (await file.length() > 20 * 1024 * 1024) {
                      throw const FormatException('Image too large');
                    }
                    final logo = await compute(
                      normalizeStoreLogo,
                      await file.readAsBytes(),
                    );
                    if (mounted) setState(() => _logo = logo);
                  }, strings.invalidLogo),
            child: Text(strings.storeLogo),
          ),
          if (_logo != null)
            TextButton(
              onPressed: _busy ? null : () => setState(() => _logo = null),
              child: Text(strings.removeLogo),
            ),
          if (_error case final error?)
            Semantics(liveRegion: true, child: Text(error)),
        ],
      ),
      actions: [
        if (existing != null)
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (dialog) => GleamModal(
                        dialog: true,
                        title: strings.removeStorePrompt,
                        icon: Icons.delete_outline,
                        content: const SizedBox.shrink(),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialog),
                            child: Text(strings.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(dialog, true),
                            child: Text(strings.remove),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true || !mounted) return;
                    await _run(() async {
                      await widget.repository.remove(existing.id);
                      if (mounted) Navigator.of(this.context).pop();
                    }, strings.storeError);
                  },
            child: Text(strings.remove),
          ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: _busy
              ? null
              : () {
                  if (_name.text.trim().isEmpty) {
                    setState(() => _error = strings.storeNameRequired);
                    return;
                  }
                  _run(() async {
                    await widget.repository.save(
                      _name.text,
                      _logo,
                      id: existing?.id,
                    );
                    if (context.mounted) Navigator.pop(context);
                  }, strings.storeError);
                },
          child: Text(strings.save),
        ),
      ],
    );
  }
}
