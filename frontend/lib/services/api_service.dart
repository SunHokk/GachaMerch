// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android Emulator  → 10.0.2.2
  // HP Fisik          → ganti dengan IP komputer (cek ipconfig)
  static const String _baseUrl = 'http://10.0.2.2:3000/api';

  static String? _token;

  static void setToken(String? token) => _token = token;
  static String? get token => _token;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<Map<String, dynamic>> _handleResponse(
      http.Response response) async {
    final Map<String, dynamic> body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw ApiException(
      body['message'] ?? 'Terjadi kesalahan.',
      response.statusCode,
    );
  }

  // ── AUTH ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );
    return _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _handleResponse(resp);
  }

  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/auth/logout'),
        headers: _headers,
      );
    } catch (_) {}
    _token = null;
  }

  static Future<Map<String, dynamic>> googleLogin({
    required String googleId,
    required String email,
    required String username,
  }) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/auth/google'),
      headers: _headers,
      body: jsonEncode({
        'google_id': googleId,
        'email': email,
        'username': username,
      }),
    );
    return _handleResponse(resp);
  }

  // ── RESOURCES ─────────────────────────────────────────────

  static Future<Map<String, dynamic>> getResources({
    String? type,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (type != null) 'type': type,
      if (search != null) 'search': search,
    };
    final uri =
        Uri.parse('$_baseUrl/resources').replace(queryParameters: params);
    final resp = await http.get(uri, headers: _headers);
    return _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> getResourceDetail(int id) async {
    final resp = await http.get(
      Uri.parse('$_baseUrl/resources/$id'),
      headers: _headers,
    );
    return _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> createResource(
      Map<String, dynamic> data) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/resources'),
      headers: _headers,
      body: jsonEncode(data),
    );
    return _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> updateResource(
      int id, Map<String, dynamic> data) async {
    final resp = await http.put(
      Uri.parse('$_baseUrl/resources/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    return _handleResponse(resp);
  }

  static Future<void> deleteResource(int id) async {
    final resp = await http.delete(
      Uri.parse('$_baseUrl/resources/$id'),
      headers: _headers,
    );
    await _handleResponse(resp);
  }

  // ── CART ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getCart() async {
    final resp = await http.get(
      Uri.parse('$_baseUrl/cart'),
      headers: _headers,
    );
    return _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> addToCart(
      int resourceId, int quantity) async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/cart'),
      headers: _headers,
      body: jsonEncode({
        'resource_id': resourceId,
        'quantity': quantity,
      }),
    );
    return _handleResponse(resp);
  }

  static Future<void> removeFromCart(int cartItemId) async {
    final resp = await http.delete(
      Uri.parse('$_baseUrl/cart/$cartItemId'),
      headers: _headers,
    );
    await _handleResponse(resp);
  }

  static Future<Map<String, dynamic>> checkout() async {
    final resp = await http.post(
      Uri.parse('$_baseUrl/cart/checkout'),
      headers: _headers,
    );
    return _handleResponse(resp);
  }
}

// ── Custom Exception ─────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
