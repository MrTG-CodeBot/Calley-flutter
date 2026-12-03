import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/user.dart';

/// Handles authentication and OTP API calls.
class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<String> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConstants.register,
      data: {
        'username': username.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    return _extractMessage(response.data, fallback: 'User registered');
  }

  Future<String> sendOtp({required String email}) async {
    final response = await _client.post(
      ApiConstants.sendOtp,
      data: {'email': email.trim()},
    );
    return _extractMessage(response.data, fallback: 'OTP sent');
  }

  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _client.post(
      ApiConstants.verifyOtp,
      data: {
        'email': email.trim(),
        'otp': otp.trim(),
      },
    );
    return _extractMessage(response.data, fallback: 'OTP Verified');
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConstants.login,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    final data = response.data;
    if (data is Map<String, dynamic> && data['user'] is Map<String, dynamic>) {
      return User.fromJson(data['user'] as Map<String, dynamic>);
    }
    throw const ApiException('Unexpected response format from login server.');
  }

  String _extractMessage(dynamic data, {required String fallback}) {
    if (data is Map<String, dynamic> && data['message'] is String) {
      return (data['message'] as String).trim();
    }
    return fallback;
  }
}
