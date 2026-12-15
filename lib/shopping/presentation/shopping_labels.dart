import 'package:intl/intl.dart';

import '../../classification/shopping_lexicon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../domain/department.dart';

extension ShoppingLabels on AppLocalizations {
  String departmentName(DepartmentId id) => switch (id) {
    DepartmentId.produce => depProduce,
    DepartmentId.bakery => depBakery,
    DepartmentId.deli => depDeli,
    DepartmentId.curedMeatsAndCheeses => depCuredMeatsAndCheeses,
    DepartmentId.dairyEggsAndChilled => depDairyEggsAndChilled,
    DepartmentId.meat => depMeat,
    DepartmentId.fish => depFish,
    DepartmentId.frozen => depFrozen,
    DepartmentId.pantry => depPantry,
    DepartmentId.drinks => depDrinks,
    DepartmentId.household => depHousehold,
    DepartmentId.personalCare => depPersonalCare,
    DepartmentId.other => depOther,
  };

  String unitName(ShoppingUnit unit, {int count = 2}) => switch (unit) {
    ShoppingUnit.g => unitG,
    ShoppingUnit.kg => unitKg,
    ShoppingUnit.ml => unitMl,
    ShoppingUnit.l => unitL,
    ShoppingUnit.pieces => unitPieces(count),
    ShoppingUnit.packs => unitPacks(count),
  };

  String displayDecimal(String value) => value.replaceAll(
    '.',
    NumberFormat.decimalPattern(localeName).symbols.DECIMAL_SEP,
  );

  String? quantityLabel(ShoppingItem item) {
    final value = item.quantityDecimal;
    if (value == null) return item.quantityText;
    final unit = item.unitId;
    final number = displayDecimal(value);
    return unit == null
        ? number
        : '$number ${unitName(ShoppingUnit.values.byName(unit), count: value == '1' ? 1 : 2)}';
  }
}
