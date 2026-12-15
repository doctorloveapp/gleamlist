import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../app/providers.dart';
import '../design_system/gleam_surfaces.dart';
import '../l10n/generated/app_localizations.dart';
import '../persistence/drift_settings_backup_repository.dart';

class SettingsBackupActions extends ConsumerStatefulWidget {
  const SettingsBackupActions({super.key});

  @override
  ConsumerState<SettingsBackupActions> createState() =>
      _SettingsBackupActionsState();
}

class _SettingsBackupActionsState extends ConsumerState<SettingsBackupActions> {
  static const _documents = MethodChannel(
    'com.danilo.gleamlist/settings_backup',
  );
  bool _busy = false;

  Future<void> _run({required bool restore}) async {
    final strings = AppLocalizations.of(context);
    final repository = DriftSettingsBackupRepository(
      ref.read(databaseProvider),
    );
    setState(() => _busy = true);
    try {
      if (restore) {
        final bytes = await _documents.invokeMethod<Uint8List>('open');
        if (bytes == null || !mounted) return;
        await repository.restoreBackup(bytes);
        _message(strings.backupRestored);
      } else {
        final day = DateFormat(
          'yyyy-MM-dd',
          strings.localeName,
        ).format(DateTime.now());
        final bytes = await repository.exportBackup();
        if (!mounted) return;
        final saved = await _documents.invokeMethod<bool>('save', {
          'name': 'Gleamlist-$day.gleamlist.json',
          'bytes': bytes,
        });
        if (saved == true) _message(strings.backupSaved);
      }
    } on FormatException {
      _message(restore ? strings.backupInvalid : strings.backupSaveError);
    } on PlatformException catch (error) {
      _message(
        restore
            ? error.code == 'backup_too_large'
                  ? strings.backupInvalid
                  : strings.backupRestoreError
            : strings.backupSaveError,
      );
    } on Exception {
      _message(restore ? strings.backupRestoreError : strings.backupSaveError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      children: [
        GleamTile(
          title: strings.backupExport,
          icon: Icons.save_alt,
          onTap: _busy ? null : () => _run(restore: false),
        ),
        const Divider(height: 1, indent: 62),
        GleamTile(
          title: strings.backupRestore,
          subtitle: strings.backupRestoreDescription,
          icon: Icons.settings_backup_restore,
          onTap: _busy ? null : () => _run(restore: true),
        ),
        if (_busy)
          LinearProgressIndicator(semanticsLabel: strings.backupWorking),
      ],
    );
  }
}
