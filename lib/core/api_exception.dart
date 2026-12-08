import 'package:dio/dio.dart';

/// Extracts a user-facing error message from the WIRRA API's
/// `{ error: "..." }` response shape, for any non-auth endpoint.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  factory ApiException.fromDioError(DioException e) {
    final data = e.response?.data;
    final message = (data is Map && data['error'] is String) ? data['error'] as String : 'Something went wrong. Please try again.';
    return ApiException(message);
  }

  @override
  String toString() => message;
}
