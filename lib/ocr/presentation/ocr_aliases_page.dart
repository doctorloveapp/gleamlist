import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';

final _ocrAliasesProvider = StreamProvider.autoDispose<List<OcrAlias>>(
  (ref) => ref.watch(ocrRepositoryProvider).watchAliases(),
);

class OcrAliasesPage extends ConsumerWidget {
  const OcrAliasesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return GleamSubpage(
      title: strings.ocrAliases,
      icon: Icons.spellcheck,
      body: ref
          .watch(_ocrAliasesProvider)
          .when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.settingsLoading,
              ),
            ),
            error: (_, _) => GleamNotice(
              strings.settingsLoadFailed,
              icon: Icons.error_outline,
            ),
            data: (aliases) => aliases.isEmpty
                ? GleamNotice(strings.noOcrAliases, icon: Icons.spellcheck)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(2, 4, 2, 18),
                    itemCount: aliases.length,
                    itemBuilder: (_, index) {
                      final alias = aliases[index];
                      return GleamCard(
                        child: GleamTile(
                          icon: Icons.spellcheck,
                          title: alias.sourceKey,
                          subtitle: alias.correctedName,
                          onTap: () async {
                            final change = await showDialog<({String? value})>(
                              context: context,
                              builder: (_) => _EditAlias(alias),
                            );
                            if (change == null || !context.mounted) return;
                            try {
                              await ref
                                  .read(ocrRepositoryProvider)
                                  .changeAlias(alias, change.value);
                            } on Exception {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(strings.shoppingError),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
    );
  }
}

class _EditAlias extends StatefulWidget {
  const _EditAlias(this.alias);
  final OcrAlias alias;
  @override
  State<_EditAlias> createState() => _EditAliasState();
}

class _EditAliasState extends State<_EditAlias> {
  late final _name = TextEditingController(text: widget.alias.correctedName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return GleamModal(
      dialog: true,
      title: widget.alias.sourceKey,
      icon: Icons.edit_outlined,
      content: TextField(
        controller: _name,
        decoration: InputDecoration(labelText: strings.ocrCorrectedName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, (value: null)),
          child: Text(strings.remove),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_name.text.trim().isNotEmpty) {
              Navigator.pop(context, (value: _name.text.trim()));
            }
          },
          child: Text(strings.save),
        ),
      ],
    );
  }
}
