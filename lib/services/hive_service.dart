import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String productsBoxName = 'products_box';
  static const String cartBoxName = 'cart_box';
  static const String favoritesBoxName = 'favorites_box';
  static const String settingsBoxName = 'settings_box';
  static const String authBoxName = 'auth_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(productsBoxName);
    await Hive.openBox(cartBoxName);
    await Hive.openBox(favoritesBoxName);
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(authBoxName);
  }

  static Box get products => Hive.box(productsBoxName);
  static Box get cart => Hive.box(cartBoxName);
  static Box get favorites => Hive.box(favoritesBoxName);
  static Box get settings => Hive.box(settingsBoxName);
  static Box get auth => Hive.box(authBoxName);
}