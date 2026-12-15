import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../design_system/dock_action.dart';
import '../../l10n/generated/app_localizations.dart';
import '../domain/ocr_geometry.dart';

class ImportScreenshotsButton extends ConsumerStatefulWidget {
  const ImportScreenshotsButton({super.key, required this.enabled});
  final bool enabled;

  @override
  ConsumerState<ImportScreenshotsButton> createState() =>
      _ImportScreenshotsButtonState();
}

class _ImportScreenshotsButtonState
    extends ConsumerState<ImportScreenshotsButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _launch(ref.read(screenshotImportProvider.notifier).recover);
    });
  }

  Future<void> _launch(Future<ImportResult?> Function() action) async {
    try {
      final result = await action();
      if (!mounted || result == null) return;
      final strings = AppLocalizations.of(context);
      _announce(
        result.recognized == 0
            ? strings.importNoProducts
            : strings.importApplied(result.recognized),
      );
    } on Exception {
      if (mounted) _announce(AppLocalizations.of(context).importFailed);
    }
  }

  void _announce(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final progress = ref.watch(screenshotImportProvider);
    return DockAction(
      onPressed: !widget.enabled || progress != null
          ? null
          : () => _launch(ref.read(screenshotImportProvider.notifier).pick),
      icon: progress == null
          ? const Icon(Icons.photo_library_outlined)
          : const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
      label: progress == null
          ? strings.importScreenshots
          : progress.total == 0
          ? strings.importingScreenshots
          : strings.importProgress(progress.done, progress.total),
    );
  }
}

class ImportWarnings extends ConsumerWidget {
  const ImportWarnings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issues =
        ref.watch(importIssuesProvider).valueOrNull ?? const <ImportIssue>[];
    if (issues.isEmpty) return const SizedBox.shrink();
    final strings = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ExpansionTile(
        title: Text(strings.importPartial),
        subtitle: Text(strings.importUndoHint),
        initiallyExpanded: true,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 112),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                issues
                    .map(
                      (issue) => strings.importScreenIssue(
                        issue.screenshot,
                        switch (issue.kind) {
                          ImportIssueKind.unreadable =>
                            strings.screenUnreadable,
                          ImportIssueKind.noRows => strings.screenNoRows,
                          ImportIssueKind.top => strings.screenTop,
                          ImportIssueKind.middle => strings.screenMiddle,
                          ImportIssueKind.bottom => strings.screenBottom,
                        },
                      ),
                    )
                    .join('\n'),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(ocrRepositoryProvider).undoImport();
              } on Exception {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.shoppingError)),
                  );
                }
              }
            },
            child: Text(strings.importUndo),
          ),
        ],
      ),
    );
  }
}
