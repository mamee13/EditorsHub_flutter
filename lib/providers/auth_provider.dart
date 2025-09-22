import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final ApiService _apiService = ApiService();

  User? _user;
  String? _token;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _user != null && _token != null;
  String? get errorMessage => _errorMessage;
  List<String> get errorLog => _apiService.errorLog;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    print("🔐 Initializing authentication...");
    try {
      _token = await _storage.read(key: 'token');
      print("🔑 Token from storage: ${_token != null ? 'exists' : 'null'}");

      // Set token in api service
      _apiService.setToken(_token);

      if (_token != null) {
        try {
          print("🌐 Validating token with backend...");
          // Add timeout to prevent hanging
          final userData = await _apiService.getCurrentUser().timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              print("⏰ Token validation timed out");
              throw Exception('Request timeout');
            },
          );
          _user = User.fromJson(userData);
          print("✅ User authenticated: ${_user?.email}");
          notifyListeners();
        } catch (e) {
          print("❌ Token validation failed: $e");
          await logout();
        }
      } else {
        print("ℹ️ No stored token found");
      }
    } catch (e) {
      print("❌ Error initializing auth: $e");
      // Force logout on any error
      await logout();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      _token = response['token'];
      _user = User.fromJson(response['user']);

      // Set token in api service
      _apiService.setToken(_token);

      await _storage.write(key: 'token', value: _token);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is ApiError ? e.message : 'Login failed';
      notifyListeners();
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.register(userData);
      _user = User.fromJson(response['user']);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is ApiError ? e.message : 'Registration failed';
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _apiService.setToken(null);
    await _storage.delete(key: 'token');
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    if (_user == null) return;

    _errorMessage = null;
    try {
      final updatedUser = await _apiService.updateProfile(_user!.id, profileData);
      _user = User.fromJson(updatedUser);
      notifyListeners();
    } catch (e) {
      _errorMessage = e is ApiError ? e.message : 'Profile update failed';
      notifyListeners();
    }
  }

  Future<void> verifyEmail(String email, String code) async {
    _errorMessage = null;
    try {
      final response = await _apiService.verifyEmail(email, code);
      _token = response['token'];
      _user = User.fromJson(response['user']);
      _apiService.setToken(_token);
      await _storage.write(key: 'token', value: _token);
      notifyListeners();
    } catch (e) {
      _errorMessage = e is ApiError ? e.message : 'Email verification failed';
      notifyListeners();
    }
  }
}