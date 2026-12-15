import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/design_system/gleamlist_theme.dart';
import 'package:gleamlist/l10n/generated/app_localizations.dart';
import 'package:gleamlist/settings/domain/shopping_preferences.dart';
import 'package:gleamlist/updates/github_release_checker.dart';
import 'package:gleamlist/updates/startup_update_check.dart';

void main() {
  const channel = MethodChannel('com.danilo.gleamlist/repository');
  const page =
      'https://github.com/doctorloveapp/gleamlist/releases/tag/GleamlistVer1.10.0';

  testWidgets(
    'a disabled preference never looks up the version or the network',
    (tester) async {
      final calls = <MethodCall>[];
      _platform(tester, channel, calls);
      var requests = 0;
      await _mount(
        tester,
        enabled: false,
        fetch: (_) async {
          requests++;
          return null;
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('List content'), findsOneWidget);
      expect(requests, 0);
      expect(calls, isEmpty);
      expect(find.text('Aggiornamento disponibile'), findsNothing);
    },
  );

  testWidgets(
    'startup stays nonblocking and resume does not repeat the lookup',
    (tester) async {
      final calls = <MethodCall>[];
      _platform(tester, channel, calls);
      final pending = Completer<String?>();
      var requests = 0;
      await _mount(
        tester,
        enabled: true,
        fetch: (_) {
          requests++;
          return pending.future;
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('List content'), findsOneWidget);
      expect(requests, 1);
      expect(find.text('Aggiornamento disponibile'), findsNothing);
      pending.complete(
        jsonEncode({
          'tag_name': 'GleamlistVer1.10.0',
          'html_url': page,
          'draft': false,
          'prerelease': false,
        }),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aggiornamento disponibile'), findsOneWidget);
      expect(find.text('Versione installata 1.9.0'), findsOneWidget);
      expect(find.text('Nuova versione 1.10.0'), findsOneWidget);
      expect(find.text('Non ora'), findsOneWidget);
      await tester.tap(find.text('Apri release'));
      await tester.pumpAndSettle();
      expect(calls.map((call) => call.method), [
        'installedVersion',
        'openRelease',
      ]);
      expect(calls.last.arguments, page);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(find.text('Aggiornamento disponibile'), findsNothing);
    },
  );
}

void _platform(
  WidgetTester tester,
  MethodChannel channel,
  List<MethodCall> calls,
) {
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    calls.add(call);
    return call.method == 'installedVersion' ? '1.9.0' : null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

Future<void> _mount(
  WidgetTester tester, {
  required bool enabled,
  required Future<String?> Function(Uri) fetch,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      preferencesProvider.overrideWith(
        (_) =>
            Stream.value(ShoppingPreferences(checkUpdatesOnStartup: enabled)),
      ),
      releaseCheckerProvider.overrideWithValue(
        GitHubReleaseChecker(fetch: fetch),
      ),
    ],
    child: MaterialApp(
      theme: gleamlistLightTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const StartupUpdateCheck(
        child: Scaffold(body: Text('List content')),
      ),
    ),
  ),
);
