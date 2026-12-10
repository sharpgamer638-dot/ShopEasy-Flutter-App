import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String _email = '';
  bool _isLoading = false;

  AuthProvider() {
    _token = HiveService.auth.get('token') as String?;
    _email = (HiveService.auth.get('email') ?? '') as String;
  }

  String? get token => _token;
  String get email => _email;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<bool> login(String email, String password) async {
    if (email.trim().isEmpty || password.length < 4) return false;
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    _token = 'token_${DateTime.now().millisecondsSinceEpoch}';
    _email = email.trim();
    await HiveService.auth.put('token', _token);
    await HiveService.auth.put('email', _email);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _token = null;
    _email = '';
    await HiveService.auth.clear();
    notifyListeners();
  }
}