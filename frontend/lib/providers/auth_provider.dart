// lib/providers/auth_provider.dart

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');
    final savedId = prefs.getInt('user_id');
    final savedName = prefs.getString('username');
    final savedEmail = prefs.getString('email');
    final savedRole = prefs.getString('role');

    if (savedToken != null && savedId != null) {
      _token = savedToken;
      _user = UserModel(
        id: savedId,
        username: savedName!,
        email: savedEmail!,
        role: savedRole!,
      );
      ApiService.setToken(_token);
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.login(email: email, password: password);
      final data = res['data'];
      _token = data['token'];
      _user = UserModel.fromJson(data['user']);
      ApiService.setToken(_token);
      await _saveToPrefs();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Connection error. Check server.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await ApiService.register(
        username: username,
        email: email,
        password: password,
      );
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Connection error. Check server.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle({
    required String googleId,
    required String email,
    required String username,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.googleLogin(
        googleId: googleId,
        email: email,
        username: username,
      );
      final data = res['data'];
      _token = data['token'];
      _user = UserModel.fromJson(data['user']);
      ApiService.setToken(_token);
      await _saveToPrefs();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    _user = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setInt('user_id', _user!.id);
    await prefs.setString('username', _user!.username);
    await prefs.setString('email', _user!.email);
    await prefs.setString('role', _user!.role);
  }
}
