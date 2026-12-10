import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../database/hive_database.dart';

/// Favourite product ids, persisted in Hive.
class FavoritesProvider extends ChangeNotifier {
  final HiveDatabase _db = HiveDatabase.instance;
  final Set<int> _ids = {};

  UnmodifiableSetView<int> get ids => UnmodifiableSetView(_ids);
  int get count => _ids.length;

  bool isFavorite(int productId) => _ids.contains(productId);

  void load() {
    _ids
      ..clear()
      ..addAll(_db.loadFavorites());
    notifyListeners();
  }

  void toggle(int productId) {
    if (!_ids.add(productId)) _ids.remove(productId);
    notifyListeners();
    _db.saveFavorites(_ids);
  }

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
    _db.saveFavorites(_ids);
  }
}
