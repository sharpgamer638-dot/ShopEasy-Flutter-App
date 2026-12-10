import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/hive_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final Map<int, Product> _favorites = {};

  FavoritesProvider() {
    final box = HiveService.favorites;
    for (final key in box.keys) {
      try {
        final map = Map<String, dynamic>.from(box.get(key) as Map);
        final p = Product.fromMap(map);
        _favorites[p.id] = p;
      } catch (_) {}
    }
  }

  List<Product> get favorites => _favorites.values.toList();
  int get count => _favorites.length;

  bool isFavorite(int id) => _favorites.containsKey(id);

  void toggle(Product product) {
    if (_favorites.containsKey(product.id)) {
      _favorites.remove(product.id);
      HiveService.favorites.delete(product.id);
    } else {
      _favorites[product.id] = product;
      HiveService.favorites.put(product.id, product.toMap());
    }
    notifyListeners();
  }
}