import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  String?    _token;
  bool       _isLoading = false;
  String?    _errorMessage;

  UserModel? get user         => _user;
  String?    get token        => _token;
  bool       get isLoading    => _isLoading;
  String?    get errorMessage => _errorMessage;
  bool       get isLoggedIn   => _token != null && _user != null;
  bool       get isAdmin      => _user?.isAdmin ?? false;

  final ApiService _api = ApiService();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ── Load saved session ─────────────────────────────────────────────────────
  Future<void> loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(AppConstants.tokenKey);
    final savedUser  = prefs.getString(AppConstants.userKey);

    if (savedToken != null && savedUser != null) {
      _token = savedToken;
      _user  = UserModel.fromJsonString(savedUser);
      notifyListeners();
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<bool> register(String username, String email, String password) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _api.post('${AppConstants.authEndpoint}/register', {
        'username': username,
        'email':    email,
        'password': password,
        'role':     'user',
      });
      await _saveSession(response['data']);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Unable to connect to server. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    try {
      final response = await _api.post('${AppConstants.authEndpoint}/login', {
        'email':    email,
        'password': password,
      });
      await _saveSession(response['data']);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Unable to connect to server. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _setLoading(false);
        return false; // User cancelled
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        _setError('Google Sign-In failed. Please try again.');
        return false;
      }

      final response = await _api.post('${AppConstants.authEndpoint}/google', {
        'idToken': idToken,
        'role':    'user',
      });
      await _saveSession(response['data']);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Google Sign-In failed. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    await prefs.remove(AppConstants.roleKey);

    _user  = null;
    _token = null;
    notifyListeners();
  }

  // ── Private helpers ────────────────────────────────────────────────────────
  Future<void> _saveSession(Map<String, dynamic> data) async {
    _token = data['token'];
    _user  = UserModel.fromJson(data['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, _token!);
    await prefs.setString(AppConstants.userKey, _user!.toJsonString());
    await prefs.setString(AppConstants.roleKey, _user!.role);

    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() => _clearError();
}