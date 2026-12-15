import '../domain/shopping_preferences.dart';

abstract interface class PreferencesRepository {
  Stream<ShoppingPreferences> watch();
}
