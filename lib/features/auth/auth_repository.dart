import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/token_storage.dart';
import 'auth_exception.dart';
import 'session_user.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// docs/api-contract.md for the exact request/response shapes.
class AuthRepository {
  AuthRepository._();
  static final instance = AuthRepository._();

  Dio get _dio => ApiClient.instance.dio;

  Future<SessionUser> login({required String email, required String password}) async {
    try {
      final res = await _dio.post('/api/auth/mobile/login', data: {'email': email, 'password': password});
      await TokenStorage.instance.save(
        accessToken: res.data['accessToken'] as String,
        refreshToken: res.data['refreshToken'] as String,
      );
      return SessionUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  /// Returns the new account's userId (used to move on to the verify screen).
  Future<String> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role, // CUSTOMER | PROFESSIONAL
    String accountKind = 'INDIVIDUAL', // INDIVIDUAL | COMPANY
    String? companyName, // required by the backend when accountKind is COMPANY
  }) async {
    try {
      final res = await _dio.post('/api/auth/register', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
        'accountKind': accountKind,
        if (companyName != null && companyName.isNotEmpty) 'companyName': companyName,
      });
      return res.data['userId'] as String;
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  Future<SessionUser> verify({required String userId, String? emailCode, String? phoneCode}) async {
    try {
      final res = await _dio.post('/api/auth/mobile/verify', data: {
        'userId': userId,
        if (emailCode != null) 'emailCode': emailCode,
        if (phoneCode != null) 'phoneCode': phoneCode,
      });
      await TokenStorage.instance.save(
        accessToken: res.data['accessToken'] as String,
        refreshToken: res.data['refreshToken'] as String,
      );
      return SessionUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  Future<void> resendCode({required String userId, required String purpose}) async {
    try {
      await _dio.post('/api/auth/resend-code', data: {'userId': userId, 'purpose': purpose});
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post('/api/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  Future<void> resetPassword({required String email, required String code, required String password}) async {
    try {
      await _dio.post('/api/auth/reset-password', data: {'email': email, 'code': code, 'password': password});
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  Future<SessionUser?> currentUser() async {
    final token = await TokenStorage.instance.readAccessToken();
    if (token == null) return null;
    try {
      final res = await _dio.get('/api/auth/me');
      final userJson = res.data['user'] as Map<String, dynamic>?;
      if (userJson == null) return null;
      return SessionUser(
        id: userJson['userId'] as String,
        name: userJson['name'] as String,
        email: userJson['email'] as String,
        role: userJson['role'] as String,
        accountKind: userJson['accountKind'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  /// Lets a CUSTOMER become a PROFESSIONAL (or back) on the same account,
  /// mirroring the website's /api/account/switch-role. That call re-signs
  /// the *web* session cookie, which doesn't help a mobile client holding
  /// its own bearer tokens — so immediately after it succeeds, this also
  /// mints a fresh token pair via the normal mobile-refresh endpoint, which
  /// (like every refresh) re-reads `user.role` from the DB, so the new
  /// tokens carry the switched role right away.
  Future<SessionUser> switchRole(String to) async {
    try {
      await _dio.post('/api/account/switch-role', data: {'to': to});
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
    final refreshToken = await TokenStorage.instance.readRefreshToken();
    if (refreshToken != null) {
      try {
        final res = await _dio.post('/api/auth/mobile/refresh', data: {'refreshToken': refreshToken});
        await TokenStorage.instance.save(
          accessToken: res.data['accessToken'] as String,
          refreshToken: res.data['refreshToken'] as String,
        );
      } catch (_) {
        // Falls back to the existing (stale-role) token pair; the next
        // natural refresh will still pick up the new role.
      }
    }
    final user = await currentUser();
    if (user == null) throw AuthException('Switched, but could not refresh your session. Please log in again.');
    return user;
  }

  Future<void> logout() async {
    final refreshToken = await TokenStorage.instance.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _dio.post('/api/auth/mobile/logout', data: {'refreshToken': refreshToken});
      } catch (_) {
        // best-effort server-side revocation; clearing local tokens below is what actually logs the device out
      }
    }
    await TokenStorage.instance.clear();
  }

  /// Native equivalent of the website's browser-redirect Google login: the
  /// app obtains the ID token itself via GoogleAuthService, and this just
  /// hands it to the same account-creation/lookup logic the web flow uses.
  /// [role] is only used when Google creates a brand-new account.
  Future<GoogleSignInResult> continueWithGoogle({required String role, required String idToken}) async {
    try {
      final res = await _dio.post('/api/auth/mobile/google', data: {'idToken': idToken, 'role': role});
      await TokenStorage.instance.save(
        accessToken: res.data['accessToken'] as String,
        refreshToken: res.data['refreshToken'] as String,
      );
      return GoogleSignInResult(
        user: SessionUser.fromJson(res.data['user'] as Map<String, dynamic>),
        requiresProfileCompletion: res.data['requiresProfileCompletion'] == true,
      );
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }

  /// Collects the phone number Google never provides, for an account that
  /// was just created via [continueWithGoogle]. The session is already
  /// valid at this point — this only fills in the missing field.
  Future<SessionUser> completeGooglePhone({required String userId, required String phone}) async {
    try {
      final res = await _dio.post('/api/auth/google/set-phone', data: {'userId': userId, 'phone': phone});
      return SessionUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthException.fromDioError(e);
    }
  }
}

class GoogleSignInResult {
  final SessionUser user;
  final bool requiresProfileCompletion;
  const GoogleSignInResult({required this.user, required this.requiresProfileCompletion});
}
