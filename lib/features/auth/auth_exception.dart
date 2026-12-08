import 'package:dio/dio.dart';

/// Wraps a user-facing error message extracted from the WIRRA API's
/// `{ error: "..." }` response shape, falling back to a generic message.
class AuthException implements Exception {
  final String message;
  final bool requiresVerification;
  final String? userId;

  AuthException(this.message, {this.requiresVerification = false, this.userId});

  factory AuthException.fromDioError(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String) ? data['error'] as String : 'Something went wrong. Please try again.';
    final requiresVerification = data is Map && data['requiresVerification'] == true;
    final userId = data is Map ? data['userId'] as String? : null;
    return AuthException(message, requiresVerification: requiresVerification, userId: userId);
  }

  @override
  String toString() => message;
}
