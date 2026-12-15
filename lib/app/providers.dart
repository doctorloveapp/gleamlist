import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../persistence/app_database.dart';
import '../persistence/drift_ocr_repository.dart';
import '../ocr/application/amazon_import_service.dart';
import '../ocr/application/screenshot_import_controller.dart';
import '../ocr/domain/ocr_geometry.dart';
import '../persistence/drift_preferences_repository.dart';
import '../persistence/drift_shopping_repository.dart';
import '../persistence/drift_store_repository.dart';
import '../persistence/drift_store_learning.dart';
import '../classification/shopping_lexicon.dart';
import '../shopping/domain/shopping_list_projection.dart';
import '../settings/domain/shopping_preferences.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(
    driftDatabase(
      name: 'gleamlist',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final preferencesProvider = StreamProvider<ShoppingPreferences>(
  (ref) => DriftPreferencesRepository(ref.watch(databaseProvider)).watch(),
);

final shoppingLexiconProvider = Provider<Future<ShoppingLexicon>>(
  (ref) => rootBundle
      .loadString('assets/locales/it/shopping.json')
      .then(ShoppingLexicon.fromJson),
);

final shoppingRepositoryProvider = Provider<DriftShoppingRepository>(
  (ref) => DriftShoppingRepository(
    ref.watch(databaseProvider),
    ref.watch(shoppingLexiconProvider),
  ),
);

final shoppingListProvider = StreamProvider<ShoppingListProjection>(
  (ref) => ref.watch(shoppingRepositoryProvider).watch(),
);

final storeRepositoryProvider = Provider<DriftStoreRepository>(
  (ref) => ref.watch(shoppingRepositoryProvider).stores,
);
final storesProvider = StreamProvider<List<Store>>(
  (ref) => ref.watch(storeRepositoryProvider).watch(),
);
final learnedAssociationsProvider = StreamProvider<List<LearnedAssociation>>(
  (ref) => ref.watch(storeRepositoryProvider).learning.watch(),
);

final ocrRepositoryProvider = Provider<DriftOcrRepository>(
  (ref) => DriftOcrRepository(
    ref.watch(databaseProvider),
    ref.watch(shoppingRepositoryProvider),
    ref.watch(shoppingLexiconProvider),
  ),
);

final screenshotImportProvider =
    StateNotifierProvider<ScreenshotImportController, ImportProgress?>(
      (ref) => ScreenshotImportController(
        ref.watch(ocrRepositoryProvider),
        AmazonImportService(ref.watch(shoppingLexiconProvider)),
        ImagePicker(),
      ),
    );

final importIssuesProvider = StreamProvider<List<ImportIssue>>(
  (ref) => ref.watch(ocrRepositoryProvider).watchIssues(),
);
