import 'api.services.dart';

class ProfileService {
  // Get current user's profile
  static Future<Map<String, dynamic>> getProfile() async {
    final response = await ApiService.get('/profile', authenticated: true);

    return Map<String, dynamic>.from(response['data']);
  }

  // Update current user's profile
  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
  }) async {
    final response = await ApiService.patch(
      '/profile',
      body: {'fullName': fullName},
      authenticated: true,
    );

    return Map<String, dynamic>.from(response['data']);
  }
}
