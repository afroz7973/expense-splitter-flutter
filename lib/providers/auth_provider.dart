import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  String? _token;
  bool _isLoading = false;

  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null;

  Future<void> loadToken() async {
    _token = await _authService.getToken();
    notifyListeners();
  }

  Future<String?> getValidToken() async {
    final newToken = await _authService.refreshToken();
    if (newToken != null) {
      _token = newToken;
      notifyListeners();
      return newToken;
    }
    await logout();
    return null;
  }
  

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.login(email, password);
    if (success) {
      _token = await _authService.getToken();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.register(name, email, password);

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
    _token = null;
    notifyListeners();
  }
}



