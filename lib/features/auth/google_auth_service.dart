import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Native Google Sign-In. Android only — the plugin has no Windows
/// implementation, and Windows would need its own OAuth "Desktop" client
/// (not yet created) plus a browser-loopback flow to use it. The resulting
/// ID token is verified server-side by the exact same code the website's
/// own Google OAuth login uses (see /api/auth/mobile/google and
/// src/lib/google-auth.ts).
class GoogleAuthService {
  GoogleAuthService._();
  static final instance = GoogleAuthService._();

  bool _initialized = false;

  bool get isSupported => defaultTargetPlatform == TargetPlatform.android;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
    _initialized = true;
  }

  /// Returns the signed-in account's Google ID token, or null if the user
  /// dismissed the account picker.
  Future<String?> signIn() async {
    await _ensureInitialized();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}

/// WIRRA's web OAuth client ID — the same value as the backend's
/// GOOGLE_CLIENT_ID env var. This is a public identifier (it only names the
/// app to Google; the token is still verified against Google's own keys
/// server-side), safe to embed in a client app, but it MUST match the
/// backend's GOOGLE_CLIENT_ID exactly or verifyGoogleIdToken() will reject
/// every sign-in with an audience mismatch.
///
/// TODO: paste in the actual value before this feature can work — it is
/// not available in this codebase (server env vars aren't committed).
const _serverClientId = 'REPLACE_WITH_WIRRA_GOOGLE_CLIENT_ID.apps.googleusercontent.com';
