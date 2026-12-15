import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/glass.dart';
import '../../design_system/gleamlist_theme.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shopping/presentation/shopping_chrome.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const _repository = MethodChannel('com.danilo.gleamlist/repository');
  late final _version = _installedVersion();

  Future<String?> _installedVersion() async {
    try {
      return (await _repository.invokeMethod<String>(
        'installedVersion',
      ))?.split('+').first;
    } on Exception {
      return null;
    }
  }

  Future<void> _openRepository(BuildContext context) async {
    try {
      await _repository.invokeMethod<void>('open');
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).aboutRepositoryError),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final style = GleamStyle.of(context);
    final text = Theme.of(context).textTheme;
    return GleamSubpage(
      title: strings.aboutTitle,
      icon: Icons.info_outline,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 22),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: GlassPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const GleamLogo(size: 38),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FutureBuilder<String?>(
                          future: _version,
                          builder: (context, snapshot) => Text(
                            snapshot.data == null
                                ? strings.appName
                                : strings.aboutAppVersion(snapshot.data!),
                            style: text.titleLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(GleamStyle.groupRadius),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final pixels =
                              (constraints.maxWidth *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .round()
                                  .clamp(1, 979);
                          return Image.asset(
                            'assets/dan_king.jpg',
                            cacheWidth: pixels,
                            fit: BoxFit.contain,
                            semanticLabel: strings.developerPortrait,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.developerName,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: style.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.developerRole,
                    style: text.bodyMedium?.copyWith(color: style.secondary),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  GleamTile(
                    icon: Icons.code_rounded,
                    title: strings.aboutRepository,
                    subtitle: 'github.com/doctorloveapp/gleamlist',
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => _openRepository(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
