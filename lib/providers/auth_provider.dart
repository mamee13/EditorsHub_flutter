import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final ApiService _apiService = ApiService();

  User? _user;
  String? _token;
  bool _isLoading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null && _token != null;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _token = await _storage.read(key: 'token');
    if (_token != null) {
      try {
        final userData = await _apiService.getCurrentUser();
        _user = User.fromJson(userData);
        notifyListeners();
      } catch (e) {
        await logout();
      }
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      _token = response['token'];
      _user = User.fromJson(response['user']);

      await _storage.write(key: 'token', value: _token);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.register(userData);
      _user = User.fromJson(response['user']);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    await _storage.delete(key: 'token');
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    if (_user == null) return;

    try {
      final updatedUser = await _apiService.updateProfile(_user!.id, profileData);
      _user = User.fromJson(updatedUser);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> verifyEmail(String email, String code) async {
    try {
      final response = await _apiService.verifyEmail(email, code);
      _token = response['token'];
      _user = User.fromJson(response['user']);
      await _storage.write(key: 'token', value: _token);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}