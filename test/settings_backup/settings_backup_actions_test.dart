import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/l10n/generated/app_localizations.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/settings_backup/settings_backup_actions.dart';

void main() {
  testWidgets(
    'a canceled document picker returns to settings without a message',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      const channel = MethodChannel('com.danilo.gleamlist/settings_backup');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(database)],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SettingsBackupActions()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ripristina impostazioni'));
      await tester.pumpAndSettle();
      expect(calls, ['open']);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );
}
