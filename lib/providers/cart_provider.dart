import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../database/hive_database.dart';
import '../models/app_state.dart';
import '../models/product.dart';

/// Cart items, persisted in Hive so the cart survives app restarts.
class CartProvider extends ChangeNotifier {
  final HiveDatabase _db = HiveDatabase.instance;
  final Map<int, CartItem> _items = {};

  UnmodifiableListView<CartItem> get items =>
      UnmodifiableListView(_items.values);

  /// Number of different products in the cart.
  int get lineCount => _items.length;

  /// Total number of units (use this for the cart badge).
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => _items.isEmpty;

  bool isInCart(int productId) => _items.containsKey(productId);

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  void load() {
    _items
      ..clear()
      ..addEntries(
          _db.loadCart().map((item) => MapEntry(item.product.id, item)));
    notifyListeners();
  }

  void add(Product product) {
    final existing = _items[product.id];
    if (existing != null) {
      existing.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    _commit();
  }

  void decrement(int productId) {
    final existing = _items[productId];
    if (existing == null) return;
    if (existing.quantity > 1) {
      existing.quantity--;
    } else {
      _items.remove(productId);
    }
    _commit();
  }

  void remove(int productId) {
    if (_items.remove(productId) != null) _commit();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _commit();
  }

  void _commit() {
    notifyListeners();
    _db.saveCart(_items.values.toList());
  }
}
