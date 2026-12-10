import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/hive_service.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  CartProvider() {
    final box = HiveService.cart;
    for (final key in box.keys) {
      try {
        final map = Map<String, dynamic>.from(box.get(key) as Map);
        final item = CartItem.fromMap(map);
        _items[item.product.id] = item;
      } catch (_) {}
    }
  }

  List<CartItem> get items => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  bool isInCart(int id) => _items.containsKey(id);

  int quantityOf(int id) => _items[id]?.quantity ?? 0;

  void add(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    _save(product.id);
    notifyListeners();
  }

  void increase(int id) {
    final item = _items[id];
    if (item == null) return;
    item.quantity++;
    _save(id);
    notifyListeners();
  }

  void decrease(int id) {
    final item = _items[id];
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
      _save(id);
    } else {
      _items.remove(id);
      HiveService.cart.delete(id);
    }
    notifyListeners();
  }

  void remove(int id) {
    _items.remove(id);
    HiveService.cart.delete(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    HiveService.cart.clear();
    notifyListeners();
  }

  void _save(int id) {
    final item = _items[id];
    if (item != null) HiveService.cart.put(id, item.toMap());
  }
}