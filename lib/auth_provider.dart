import 'package:flutter/material.dart';
import 'services/auth_service.dart';

enum AuthStatus { unauthenticated, authenticating, authenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  AuthStatus _status = AuthStatus.unauthenticated;
  String? _token;
  String? _userName;
  String? _userAvatar;
  String? _errorMessage;

  AuthStatus get status => _status;
  String? get token => _token;
  String? get userName => _userName;
  String? get userAvatar => _userAvatar;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> _fetchAndSetProfile() async {
    final profile = await _authService.getUserProfile();
    if (profile != null) {
      _userName = '${profile['first_name']} ${profile['last_name']}';
      _userAvatar = profile['avatar'];
    }
  }

  Future<void> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _authService.login(email, password);
      if (token != null) {
        _token = token;
        await _fetchAndSetProfile(); // Fetch info from /users/2
        _status = AuthStatus.authenticated;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final (token, name) = await _authService.loginWithGoogle();
      _token = token;
      _userName = name;
      _userAvatar = await _authService.getUserAvatar();
      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Google Login failed';
    }
    notifyListeners();
  }

  Future<void> loginWithBiometrics() async {
    final success = await _authService.authenticateBiometric();
    if (success) {
      final storedToken = await _authService.getToken();
      if (storedToken != null) {
        _token = storedToken;
        _userName = await _authService.getUserName();
        _userAvatar = await _authService.getUserAvatar();
        _status = AuthStatus.authenticated;
        notifyListeners();
      }
    }
  }

  Future<void> register(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authService.register(email, password);
      if (success) {
        _status = AuthStatus.unauthenticated;
        _errorMessage = 'Success! You can now login.';
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  void logout() {
    _authService.logout();
    _token = null;
    _userName = null;
    _userAvatar = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }
}
