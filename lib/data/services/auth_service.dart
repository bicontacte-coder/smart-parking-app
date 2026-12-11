import 'api.services.dart';

class AuthService {
  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );

    // Extract JWT from backend response
    final token = response['data']['token'];

    // Save JWT locally
    await ApiService.saveToken(token);

    return response['data'];
  }

  // Register
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/register',
      body: {'fullName': fullName, 'email': email, 'password': password},
    );

    return response['data'];
  }

  // Logout
  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
