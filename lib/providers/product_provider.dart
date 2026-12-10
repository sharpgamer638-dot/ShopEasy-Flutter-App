import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../database/hive_database.dart';
import '../models/app_state.dart';
import '../models/product.dart';

/// Loads products from the network, caches them in Hive, and falls back to the
/// cache when offline.
///
/// Status meaning:
///  - loading : first load, nothing to show yet
///  - success : fresh data from the network
///  - offline : network failed but cached products are being shown
///  - error   : network failed AND there is no cache
///
/// Replace [apiUrl] if ShopEasy already uses another products API
/// (then adjust Product.fromJson in models/product.dart to match its JSON).
class ProductProvider extends ChangeNotifier {
  ProductProvider({http.Client? client}) : _client = client ?? http.Client();

  static const String apiUrl = 'https://fakestoreapi.com/products';

  final http.Client _client;
  final HiveDatabase _db = HiveDatabase.instance;

  ViewStatus _status = ViewStatus.initial;
  List<Product> _products = [];
  String? _errorMessage;
  bool _isRefreshing = false;
  bool _isFetching = false;
  DateTime? _lastSynced;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  ViewStatus get status => _status;
  UnmodifiableListView<Product> get products => UnmodifiableListView(_products);
  String? get errorMessage => _errorMessage;
  bool get isOffline => _status == ViewStatus.offline;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastSynced => _lastSynced;

  Product? getById(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Product> byIds(Set<int> ids) =>
      _products.where((p) => ids.contains(p.id)).toList();

  /// Shows cached products immediately, then refreshes from the network.
  Future<void> init() async {
    final cached = _db.getCachedProducts();
    if (cached.isNotEmpty) {
      _products = cached;
      _lastSynced = _db.lastSync;
      _status = ViewStatus.success;
      notifyListeners();
    }

    _connectivitySub =
        Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) {
        // Internet came back: refresh automatically.
        if (_status == ViewStatus.offline || _status == ViewStatus.error) {
          fetchProducts();
        }
      } else if (_products.isNotEmpty && _status != ViewStatus.offline) {
        _status = ViewStatus.offline;
        notifyListeners();
      }
    });

    await fetchProducts();
  }

  Future<void> fetchProducts() async {
    if (_isFetching) return;
    _isFetching = true;

    if (_products.isEmpty) {
      _status = ViewStatus.loading;
    } else {
      _isRefreshing = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _client
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw HttpException('Server error (${response.statusCode})');
      }
      final decoded = jsonDecode(response.body) as List<dynamic>;
      final fresh = decoded
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      await _db.cacheProducts(fresh);
      _products = fresh;
      _lastSynced = DateTime.now();
      _status = ViewStatus.success;
    } catch (e) {
      final noInternet = e is SocketException ||
          e is TimeoutException ||
          e is http.ClientException;
      if (_products.isNotEmpty) {
        // Offline but we have cached data to show.
        _status = ViewStatus.offline;
      } else {
        _status = ViewStatus.error;
        _errorMessage = noInternet
            ? 'No internet connection and no saved products yet.'
            : 'Something went wrong. Please try again.';
      }
    } finally {
      _isFetching = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _client.close();
    super.dispose();
  }
}
