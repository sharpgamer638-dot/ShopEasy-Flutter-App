import 'package:flutter/foundation.dart';

import '../database/hive_database.dart';
import '../models/app_state.dart';

/// Authentication state + auth token (persisted in Hive so the user stays
/// logged in after the app restarts, even offline).
///
/// login() is a local/mock login so the app works without a backend.
/// To use a real API, replace the body marked "MOCK LOGIN" with an HTTP call
/// and store the token it returns.
class AuthProvider extends ChangeNotifier {
  final HiveDatabase _db = HiveDatabase.instance;

  AuthStatus _status = AuthStatus.unknown;
  String? _token;
  String? _email;
  String? _userName;
  String? _errorMessage;

  AuthStatus get status => _status;
  String? get token => _token;
  String? get email => _email;
  String? get userName => _userName;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  /// Headers to attach to authenticated API calls.
  Map<String, String> get authHeaders =>
      _token == null ? {} : {'Authorization': 'Bearer $_token'};

  /// Restores a saved session from Hive.
  void load() {
    final savedToken = _db.authToken;
    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      _email = _db.authEmail;
      _userName = _db.authName;
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // ---- MOCK LOGIN (replace with a real API call if you have one) ----
    await Future.delayed(const Duration(milliseconds: 800));
    final cleanEmail = email.trim();
    if (!cleanEmail.contains('@') || password.length < 6) {
      _status = AuthStatus.error;
      _errorMessage =
          'Enter a valid email and a password of at least 6 characters.';
      notifyListeners();
      return false;
    }
    final newToken = 'shopeasy_${DateTime.now().millisecondsSinceEpoch}';
    // ---------------------------------------------------------------

    _token = newToken;
    _email = cleanEmail;
    _userName = cleanEmail.split('@').first;
    _status = AuthStatus.authenticated;
    notifyListeners();

    await _db.saveAuth(token: newToken, email: _email!, name: _userName!);
    return true;
  }

  Future<void> logout() async {
    _token = null;
    _email = null;
    _userName = null;
    _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    await _db.clearAuth();
  }
}
