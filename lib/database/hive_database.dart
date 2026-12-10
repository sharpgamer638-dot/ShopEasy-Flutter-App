import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/app_state.dart';
import '../models/product.dart';

/// Single place that owns every Hive box.
/// Call `await HiveDatabase.instance.init();` once in main() before runApp().
class HiveDatabase {
  HiveDatabase._();
  static final HiveDatabase instance = HiveDatabase._();

  static const String productsBoxName = 'products_box';
  static const String cartBoxName = 'cart_box';
  static const String favoritesBoxName = 'favorites_box';
  static const String settingsBoxName = 'settings_box';
  static const String authBoxName = 'auth_box';

  late Box<Product> _productsBox;
  late Box _cartBox;
  late Box _favoritesBox;
  late Box _settingsBox;
  late Box _authBox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductAdapter());
    }
    _productsBox = await Hive.openBox<Product>(productsBoxName);
    _cartBox = await Hive.openBox(cartBoxName);
    _favoritesBox = await Hive.openBox(favoritesBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
    _authBox = await Hive.openBox(authBoxName);
    _initialized = true;
  }

  // ---------------------------------------------------------------- products
  List<Product> getCachedProducts() => _productsBox.values.toList();

  Future<void> cacheProducts(List<Product> products) async {
    await _productsBox.clear();
    await _productsBox.putAll({for (final p in products) p.id: p});
    await _settingsBox.put('lastSync', DateTime.now().toIso8601String());
  }

  DateTime? get lastSync {
    final raw = _settingsBox.get('lastSync');
    return raw is String ? DateTime.tryParse(raw) : null;
  }

  // -------------------------------------------------------------------- cart
  List<CartItem> loadCart() {
    final raw = _cartBox.get('items');
    if (raw is! String) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    await _cartBox.put(
        'items', jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  // --------------------------------------------------------------- favorites
  Set<int> loadFavorites() {
    final raw = _favoritesBox.get('ids');
    if (raw is! List) return <int>{};
    return raw.whereType<int>().toSet();
  }

  Future<void> saveFavorites(Set<int> ids) async {
    await _favoritesBox.put('ids', ids.toList());
  }

  // ------------------------------------------------------------- preferences
  bool get isDarkMode =>
      (_settingsBox.get('isDarkMode', defaultValue: false) as bool);

  Future<void> setDarkMode(bool value) => _settingsBox.put('isDarkMode', value);

  bool get hasSeenOnboarding =>
      (_settingsBox.get('hasSeenOnboarding', defaultValue: false) as bool);

  Future<void> setHasSeenOnboarding(bool value) =>
      _settingsBox.put('hasSeenOnboarding', value);

  // -------------------------------------------------------------------- auth
  String? get authToken => _authBox.get('token') as String?;
  String? get authEmail => _authBox.get('email') as String?;
  String? get authName => _authBox.get('name') as String?;

  Future<void> saveAuth({
    required String token,
    required String email,
    required String name,
  }) async {
    await _authBox.putAll({'token': token, 'email': email, 'name': name});
  }

  Future<void> clearAuth() => _authBox.clear();
}
