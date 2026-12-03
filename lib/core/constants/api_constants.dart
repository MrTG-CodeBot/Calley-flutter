/// API endpoints and network configuration for Calley.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://mock-api.calleyacd.com/api';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Auth endpoints
  static const String register = '/auth/register';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String login = '/auth/login';

  // List endpoints
  static const String lists = '/list';
  static String listDetails(String listId) => '/list/$listId';
}
