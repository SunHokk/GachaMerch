import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // ── Token management ───────────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── GET ────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> get(String endpoint) async {
    final headers = await _authHeaders();
    final response = await http
        .get(Uri.parse(endpoint), headers: headers)
        .timeout(const Duration(seconds: 15));
    return _handleResponse(response);
  }

  // ── POST ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http
        .post(
          Uri.parse(endpoint),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return _handleResponse(response);
  }

  // ── PUT ────────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http
        .put(
          Uri.parse(endpoint),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return _handleResponse(response);
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> delete(String endpoint) async {
    final headers = await _authHeaders();
    final response = await http
        .delete(Uri.parse(endpoint), headers: headers)
        .timeout(const Duration(seconds: 15));
    return _handleResponse(response);
  }

  // ── Multipart POST (for light cone image upload) ────────────────────────────
  Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields,
    File? imageFile,
  ) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse(endpoint));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    fields.forEach((key, value) => request.fields[key] = value);

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // ── Multipart PUT (for light cone image update) ────────────────────────────
  Future<Map<String, dynamic>> putMultipart(
    String endpoint,
    Map<String, String> fields,
    File? imageFile,
  ) async {
    final token = await getToken();
    final request = http.MultipartRequest('PUT', Uri.parse(endpoint));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    fields.forEach((key, value) => request.fields[key] = value);

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }

    final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  // ── Response handler ───────────────────────────────────────────────────────
  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw ApiException(
      message: body['message'] ?? 'Something went wrong.',
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}