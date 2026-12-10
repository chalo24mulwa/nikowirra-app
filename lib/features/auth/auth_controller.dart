import 'package:flutter/foundation.dart';
import '../../core/api_client.dart';
import '../notifications/push_service.dart';
import 'auth_repository.dart';
import 'session_user.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

/// App-wide session state. Call [bootstrap] once at startup to silently
/// restore a session from the stored refresh token, if any.
class AuthController extends ChangeNotifier {
  AuthController._() {
    ApiClient.instance.onSessionExpired = _onSessionExpired;
  }
  static final instance = AuthController._();

  AuthStatus status = AuthStatus.checking;
  SessionUser? user;

  Future<void> bootstrap() async {
    final restored = await AuthRepository.instance.currentUser();
    user = restored;
    status = restored != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
    if (restored != null) {
      PushService.instance.registerForCurrentUser();
    }
  }

  /// Called when the backend rejects our refresh token (expired/revoked
  /// session). Unlike [logout], there's no valid token left to call the
  /// logout endpoint with, so this only clears local state.
  void _onSessionExpired() {
    if (status != AuthStatus.authenticated) return;
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void setAuthenticated(SessionUser sessionUser) {
    user = sessionUser;
    status = AuthStatus.authenticated;
    notifyListeners();
    PushService.instance.registerForCurrentUser();
  }

  /// Deliberately does NOT unregister this device's push token: a
  /// professional who goes online, then logs out, still expects to be
  /// pinged for nearby requests as long as the device has internet — the
  /// backend already re-associates a token with whoever logs in next
  /// (upsert-by-token in /api/notifications/device-token), so leaving it
  /// registered here is safe.
  Future<void> logout() async {
    await AuthRepository.instance.logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
