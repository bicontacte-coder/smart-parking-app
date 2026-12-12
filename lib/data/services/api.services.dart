import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_parking_app/core/constants/api_constants.dart';

class ApiService {
  // Save JWT after successful login
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Retrieve Saved JWT
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = jsonDecode(
        utf8.decode(
          base64Url.decode(base64Url.normalize(parts[1])),
        ),
      );
      final exp = payload['exp'];
      if (exp is! num ||
          DateTime.now().millisecondsSinceEpoch >= exp * 1000) {
        return null;
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  // Remove JWT on logout
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Generic Post request
  static Future<Map<String, dynamic>> post(
    String endpoint, {
    required Map<String, dynamic> body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (authenticated) {
      final token = await getToken();

      if (token != null) {
        headers['authorization'] = 'Bearer $token';
      }
    }

    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  // Generic GET request
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool authenticated = false,
  }) async {
    final headers = <String, String>{};

    if (authenticated) {
      final token = await getToken();

      if (token != null) {
        headers['authorization'] = 'Bearer $token';
      }
    }

    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}$endpoint'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // Handke server responses
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected server response');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['message'] ?? 'Request failed');
    }

    return decoded;
  }

  // Generic PATCH request
  static Future<Map<String, dynamic>> patch(
    String endpoint, {
    required Map<String, dynamic> body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (authenticated) {
      final token = await getToken();

      if (token != null) {
        headers['authorization'] = 'Bearer $token';
      }
    }

    final response = await http.patch(
      Uri.parse('${ApiConstants.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }
}
