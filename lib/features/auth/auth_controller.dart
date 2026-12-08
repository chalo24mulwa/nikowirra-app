import 'package:flutter/foundation.dart';
import 'auth_repository.dart';
import 'session_user.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

/// App-wide session state. Call [bootstrap] once at startup to silently
/// restore a session from the stored refresh token, if any.
class AuthController extends ChangeNotifier {
  AuthController._();
  static final instance = AuthController._();

  AuthStatus status = AuthStatus.checking;
  SessionUser? user;

  Future<void> bootstrap() async {
    final restored = await AuthRepository.instance.currentUser();
    user = restored;
    status = restored != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  void setAuthenticated(SessionUser sessionUser) {
    user = sessionUser;
    status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthRepository.instance.logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
