enum OcrImportMode { merge, replace }

final class ShoppingPreferences {
  const ShoppingPreferences({
    this.ocrImportMode = OcrImportMode.merge,
    this.autoAssignStores = false,
    this.checkUpdatesOnStartup = false,
  });

  final OcrImportMode ocrImportMode;
  final bool autoAssignStores;
  final bool checkUpdatesOnStartup;
}
