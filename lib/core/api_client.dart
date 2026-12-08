import 'package:dio/dio.dart';
import 'constants.dart';
import 'token_storage.dart';

/// Thin, shared HTTP client used by every feature. Talks directly to the
/// existing WIRRA Next.js API (no backend of NikoWirra's own) and
/// transparently attaches/refreshes the bearer access token issued by
/// /api/auth/mobile/*. A 401 that isn't from the refresh call itself
/// triggers exactly one silent refresh-and-retry before giving up.
class ApiClient {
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

  Future<bool> _tryRefresh() async {
    final refreshToken = await TokenStorage.instance.readRefreshToken();
    if (refreshToken == null) return false;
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
      return false;
    }
  }
}
