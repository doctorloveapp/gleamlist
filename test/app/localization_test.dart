import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/gleamlist_app.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/l10n/generated/app_localizations.dart';
import 'package:gleamlist/settings/domain/shopping_preferences.dart';
import 'package:gleamlist/shopping/domain/shopping_list_projection.dart';

void main() {
  testWidgets('Italian defaults are localized, including locale fallback', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('fr');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shoppingListProvider.overrideWith(
            (ref) => Stream.value(ShoppingListProjection([], [], false)),
          ),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(const ShoppingPreferences()),
          ),
        ],
        child: const GleamlistApp(enableScreenshotImport: false),
      ),
    );
    await tester.pumpAndSettle();

    final localizations = AppLocalizations.of(
      tester.element(find.text('Gleamlist')),
    );
    expect(localizations.localeName, 'it');
    await tester.tap(find.byTooltip('Impostazioni'));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsOneWidget);
    expect(find.text('Unisci'), findsOneWidget);
    expect(find.text('Disattiva'), findsOneWidget);
  });
}
