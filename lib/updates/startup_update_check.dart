import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../design_system/gleam_surfaces.dart';
import '../l10n/generated/app_localizations.dart';
import 'github_release_checker.dart';

final releaseCheckerProvider = Provider<GitHubReleaseChecker>(
  (_) => const GitHubReleaseChecker(),
);

class StartupUpdateCheck extends ConsumerStatefulWidget {
  const StartupUpdateCheck({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<StartupUpdateCheck> createState() => _StartupUpdateCheckState();
}

class _StartupUpdateCheckState extends ConsumerState<StartupUpdateCheck> {
  static const _platform = MethodChannel('com.danilo.gleamlist/repository');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  Future<void> _check() async {
    try {
      final preferences = await ref.read(preferencesProvider.future);
      if (!mounted || !preferences.checkUpdatesOnStartup) return;
      final version = await _platform.invokeMethod<String>('installedVersion');
      if (!_enabledNow) return;
      final release = await ref
          .read(releaseCheckerProvider)
          .check(enabled: true, installedVersion: version);
      if (_enabledNow && release != null) await _showRelease(release);
    } on Exception {
      // The list remains usable when version metadata or the network is unavailable.
    }
  }

  bool get _enabledNow =>
      mounted &&
      ref.read(preferencesProvider).valueOrNull?.checkUpdatesOnStartup == true;

  Future<void> _showRelease(AvailableRelease release) async {
    final strings = AppLocalizations.of(context);
    final open = await showDialog<bool>(
      context: context,
      builder: (dialog) => GleamModal(
        dialog: true,
        title: strings.updateAvailable,
        icon: Icons.system_update_alt_rounded,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.updateInstalledVersion(release.installed)),
            const SizedBox(height: 8),
            Text(strings.updateNewVersion(release.available)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(strings.updateNotNow),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialog, true),
            icon: const Icon(Icons.open_in_new),
            label: Text(strings.updateOpenRelease),
          ),
        ],
      ),
    );
    if (open == true && mounted) {
      await _platform.invokeMethod<void>(
        'openRelease',
        release.page.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
