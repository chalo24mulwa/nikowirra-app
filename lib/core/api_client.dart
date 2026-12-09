import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'constants.dart';
import 'token_storage.dart';

/// Thin, shared HTTP client used by every feature. Talks directly to the
/// existing WIRRA Next.js API (no backend of NikoWirra's own) and
/// transparently attaches/refreshes the bearer access token issued by
/// /api/auth/mobile/*. A 401 that isn't from the refresh call itself
/// triggers exactly one silent refresh-and-retry before giving up.
class ApiClient {
  /// Set by AuthController at startup; called when the refresh token itself
  /// is rejected, so the app can bounce back to the login screen instead of
  /// every screen just failing silently forever.
  VoidCallback? onSessionExpired;

  ApiClient._() {
    _dio = Dio(BaseOptions(baseUrl: kApiBaseUrl, connectTimeout: const Duration(seconds: 15)));
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.instance.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isRefreshCall = error.requestOptions.path.contains('/api/auth/mobile/refresh');
          if (error.response?.statusCode == 401 && !isRefreshCall) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              try {
                final retried = await _dio.fetch(error.requestOptions);
                return handler.resolve(retried);
              } catch (_) {
                // fall through to the original error below
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static final instance = ApiClient._();
  late final Dio _dio;

  Dio get dio => _dio;

  // The refresh token is one-time-use (rotated server-side on every call), so
  // concurrent 401s must share a single in-flight refresh instead of each
  // racing to redeem it — the loser would otherwise see its refresh rejected
  // and wrongly force a logout.
  Future<bool>? _refreshing;

  Future<bool> _tryRefresh() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final refreshToken = await TokenStorage.instance.readRefreshToken();
    if (refreshToken == null) {
      onSessionExpired?.call();
      return false;
    }
    try {
      final plain = Dio(BaseOptions(baseUrl: kApiBaseUrl));
      final res = await plain.post('/api/auth/mobile/refresh', data: {'refreshToken': refreshToken});
      await TokenStorage.instance.save(
        accessToken: res.data['accessToken'] as String,
        refreshToken: res.data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      await TokenStorage.instance.clear();
      onSessionExpired?.call();
      return false;
    }
  }
}
