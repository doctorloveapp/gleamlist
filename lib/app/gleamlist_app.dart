import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/gleamlist_theme.dart';
import '../design_system/gleam_surfaces.dart';
import '../l10n/generated/app_localizations.dart';
import '../ocr/presentation/ocr_probe_page.dart';
import '../ocr/presentation/ocr_aliases_page.dart';
import '../persistence/drift_preferences_repository.dart';
import '../shopping/presentation/shopping_page.dart';
import '../shopping/presentation/department_order_page.dart';
import '../settings/domain/shopping_preferences.dart';
import '../settings/presentation/stores_page.dart';
import '../settings/presentation/about_page.dart';
import '../settings/presentation/learned_stores_page.dart';
import '../settings_backup/settings_backup_actions.dart';
import '../updates/startup_update_check.dart';
import 'providers.dart';

class GleamlistApp extends StatelessWidget {
  const GleamlistApp({
    super.key,
    this.enableOcrProbe = false,
    this.enableScreenshotImport = true,
    this.enableStartupUpdates = false,
  });

  final bool enableOcrProbe;
  final bool enableScreenshotImport;
  final bool enableStartupUpdates;

  @override
  Widget build(BuildContext context) {
    final shopping = ShoppingPage(
      enableScreenshotImport: enableScreenshotImport,
      settings: _InitialSettings(enableOcrProbe: enableOcrProbe),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: gleamlistLightTheme(),
      themeMode: ThemeMode.light,
      home: enableStartupUpdates
          ? StartupUpdateCheck(child: shopping)
          : shopping,
    );
  }
}

class _InitialSettings extends ConsumerWidget {
  const _InitialSettings({required this.enableOcrProbe});

  final bool enableOcrProbe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return GleamSubpage(
      title: strings.settingsTitle,
      subtitle: strings.appName,
      icon: Icons.settings_outlined,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 20),
        children: [
          GleamCard(
            child: Column(
              children: [
                GleamTile(
                  title: strings.stores,
                  icon: Icons.storefront_outlined,
                  tint: const Color(0xFFE7F5EF),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(builder: (_) => const StoresPage()),
                  ),
                ),
                const Divider(height: 1, indent: 62),
                GleamTile(
                  title: strings.learnedStores,
                  icon: Icons.history,
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearnedStoresPage(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 62),
                GleamTile(
                  title: strings.departmentOrder,
                  icon: Icons.reorder,
                  tint: const Color(0xFFF9EEDD),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const DepartmentOrderPage(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 62),
                GleamTile(
                  title: strings.ocrAliases,
                  icon: Icons.spellcheck,
                  tint: const Color(0xFFEDEAF8),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const OcrAliasesPage(),
                    ),
                  ),
                ),
                if (enableOcrProbe)
                  GleamTile(
                    icon: Icons.document_scanner_outlined,
                    title: strings.ocrProbeTitle,
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const OcrProbePage(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          GleamCard(
            child: Column(
              children: ref
                  .watch(preferencesProvider)
                  .when(
                    data: (preferences) => <Widget>[
                      GleamTile(
                        icon: Icons.document_scanner_outlined,
                        title: strings.ocrImportMode,
                        subtitle: switch (preferences.ocrImportMode) {
                          OcrImportMode.merge => strings.ocrMerge,
                          OcrImportMode.replace => strings.ocrReplace,
                        },
                        onTap: () async {
                          final mode = await showGleamSheet<OcrImportMode>(
                            context,
                            (sheet) => GleamModal(
                              title: strings.ocrImportMode,
                              icon: Icons.document_scanner_outlined,
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final (mode, label) in [
                                    (OcrImportMode.merge, strings.ocrMerge),
                                    (OcrImportMode.replace, strings.ocrReplace),
                                  ])
                                    GleamTile(
                                      title: label,
                                      selected:
                                          mode == preferences.ocrImportMode,
                                      onTap: () =>
                                          Navigator.of(sheet).pop(mode),
                                    ),
                                ],
                              ),
                            ),
                          );
                          if (mode == null || !context.mounted) return;
                          try {
                            await DriftPreferencesRepository(
                              ref.read(databaseProvider),
                            ).setImportMode(mode);
                          } on Exception {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(strings.settingsLoadFailed),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const Divider(height: 1, indent: 62),
                      SwitchListTile(
                        secondary: const GleamBadge(
                          Icons.auto_awesome_outlined,
                          tint: Color(0xFFE7F5EF),
                        ),
                        title: Text(strings.autoAssignStores),
                        value: preferences.autoAssignStores,
                        onChanged: (enabled) async {
                          try {
                            await ref
                                .read(storeRepositoryProvider)
                                .learning
                                .setAutomatic(enabled);
                          } on Exception {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(strings.storeError)),
                              );
                            }
                          }
                        },
                        subtitle: Text(
                          preferences.autoAssignStores
                              ? strings.enabled
                              : strings.disabled,
                        ),
                      ),
                      const Divider(height: 1, indent: 62),
                      SwitchListTile(
                        secondary: const GleamBadge(
                          Icons.system_update_alt_rounded,
                        ),
                        title: Text(strings.updateCheckAtStartup),
                        value: preferences.checkUpdatesOnStartup,
                        onChanged: (enabled) async {
                          try {
                            await DriftPreferencesRepository(
                              ref.read(databaseProvider),
                            ).setCheckUpdatesOnStartup(enabled);
                          } on Exception {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(strings.settingsLoadFailed),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                    error: (_, _) => <Widget>[
                      Text(strings.settingsLoadFailed),
                      TextButton(
                        onPressed: () => ref.invalidate(preferencesProvider),
                        child: Text(strings.retry),
                      ),
                    ],
                    loading: () => <Widget>[
                      Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: strings.settingsLoading,
                        ),
                      ),
                    ],
                  ),
            ),
          ),
          const GleamCard(child: SettingsBackupActions()),
          GleamCard(
            child: GleamTile(
              icon: Icons.info_outline,
              title: strings.aboutTitle,
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const AboutPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
