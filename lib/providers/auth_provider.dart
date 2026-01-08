import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null && _token != null;

  AuthProvider() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    _token = StorageService.getToken();
    final userId = StorageService.getUserId();
    
    if (_token != null && userId != null) {
      _currentUser = User(
        id: userId,
        userName: StorageService.getUserName() ?? '',
        email: StorageService.getUserEmail() ?? '',
        fullName: StorageService.getUserFullName() ?? '',
        createdAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = LoginRequest(email: email, password: password);
      final response = await ApiService.login(request);

      if (response.success && response.data != null) {
        final authResponse = response.data!;
        if (authResponse.success && authResponse.user != null && authResponse.token != null) {
          _currentUser = authResponse.user;
          _token = authResponse.token;
          
          await StorageService.saveUser(authResponse.user!, authResponse.token!);
          
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _errorMessage = response.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Giriş yapılırken bir hata oluştu: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String userName,
    required String email,
    required String fullName,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = RegisterRequest(
        userName: userName,
        email: email,
        fullName: fullName,
        password: password,
      );
      final response = await ApiService.register(request);

      if (response.success && response.data != null) {
        final authResponse = response.data!;
        if (authResponse.success && authResponse.user != null && authResponse.token != null) {
          _currentUser = authResponse.user;
          _token = authResponse.token;
          
          await StorageService.saveUser(authResponse.user!, authResponse.token!);
          
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _errorMessage = response.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Kayıt olurken bir hata oluştu: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Backend'e logout isteği gönder
      await ApiService.logout();
    } catch (e) {
      // Hata olsa bile local logout yap
      print('Logout error: $e');
    }
    
    // Local storage'ı temizle
    await StorageService.logout();
    _currentUser = null;
    _token = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
