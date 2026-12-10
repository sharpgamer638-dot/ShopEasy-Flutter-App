import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/hive_service.dart';
import '../services/product_api.dart';

enum ProductStatus { loading, success, offline, error }

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  ProductStatus _status = ProductStatus.loading;
  String _errorMessage = '';
  String _searchQuery = '';
  bool _isFetching = false;

  List<Product> get products => _products;
  ProductStatus get status => _status;
  String get errorMessage => _errorMessage;

  List<Product> get filteredProducts {
    if (_searchQuery.isEmpty) return _products;
    final q = _searchQuery.toLowerCase();
    return _products
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  Product? getById(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    if (_isFetching) return;
    _isFetching = true;
    _errorMessage = '';

    // Show cached products immediately if we have them.
    final cached = _readCache();
    if (cached.isNotEmpty) {
      _products = cached;
      _status = ProductStatus.success;
    } else {
      _status = ProductStatus.loading;
    }
    notifyListeners();

    try {
      final fresh = await ProductApi.fetchProducts();
      _products = fresh;
      await _saveCache(fresh);
      _status = ProductStatus.success;
    } catch (e) {
      if (cached.isNotEmpty) {
        _products = cached;
        _status = ProductStatus.offline;
      } else {
        _status = ProductStatus.error;
        _errorMessage = 'No internet and no saved products yet.';
      }
    } finally {
      _isFetching = false;
    }
    notifyListeners();
  }

  Future<void> _saveCache(List<Product> list) async {
    final box = HiveService.products;
    await box.clear();
    await box.putAll({for (final p in list) p.id: p.toMap()});
  }

  List<Product> _readCache() {
    try {
      return HiveService.products.values
          .map((v) => Product.fromMap(Map<String, dynamic>.from(v as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}