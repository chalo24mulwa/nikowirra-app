import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'push_repository.dart';

/// Wires FCM into the app on Android only — there's no mature FCM-for-Win32
/// path, so the Windows build keeps relying on in-app polling (per the
/// NikoWirra plan, Phase 4). Safe to call on any platform: it's a no-op
/// everywhere else.
class PushService {
  PushService._();
  static final instance = PushService._();

  String? _lastRegisteredToken;
  bool _listening = false;

  bool get _supported => defaultTargetPlatform == TargetPlatform.android;

  /// Call once the user is authenticated (right after login/verify, and
  /// after a restored session on app start).
  Future<void> registerForCurrentUser() async {
    if (!_supported) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null) {
        await PushRepository.instance.registerToken(token, 'android');
        _lastRegisteredToken = token;
      }
      if (!_listening) {
        _listening = true;
        messaging.onTokenRefresh.listen((newToken) {
          PushRepository.instance.registerToken(newToken, 'android').catchError((_) {});
          _lastRegisteredToken = newToken;
        });
      }
    } catch (_) {
      // Push registration is a nice-to-have; never block login on it.
    }
  }

  /// Call on logout so this device stops receiving pushes for the account
  /// that just signed out.
  Future<void> unregisterCurrentDevice() async {
    if (!_supported || _lastRegisteredToken == null) return;
    try {
      await PushRepository.instance.unregisterToken(_lastRegisteredToken!);
    } catch (_) {
    } finally {
      _lastRegisteredToken = null;
    }
  }
}
