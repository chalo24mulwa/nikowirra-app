import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/role_router.dart';
import 'features/update/models.dart';
import 'features/update/update_banner.dart';
import 'features/update/update_service.dart';
import 'shared/widgets/branded_home.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // Firebase (push notifications, crash reporting) is Android-only for
    // now — Crashlytics has no Windows support, and FCM has no mature
    // Win32 path either. See PushService.
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Firebase.initializeApp();
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
    runApp(const NikoWirraApp());
  }, (error, stack) {
    // Catches anything outside the Flutter framework's own error zone (e.g.
    // an unawaited Future) so it can't silently take the app down; already
    // forwarded to Crashlytics above when available.
    if (defaultTargetPlatform != TargetPlatform.android) {
      debugPrint('Unhandled error: $error\n$stack');
    }
  });
}

class NikoWirraApp extends StatelessWidget {
  const NikoWirraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NikoWirra',
      debugShowCheckedModeBanner: false,
      theme: buildWirraTheme(),
      home: const _RootGate(),
    );
  }
}

/// Decides, once at startup, whether to show the branded splash (while
/// restoring a session), the login flow, or the signed-in role dashboard.
class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  AvailableUpdate? _update;

  @override
  void initState() {
    super.initState();
    AuthController.instance.addListener(_onAuthChanged);
    AuthController.instance.bootstrap();
    UpdateService.instance.checkForUpdate().then((update) {
      if (mounted && update != null) setState(() => _update = update);
    });
  }

  @override
  void dispose() {
    AuthController.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.instance;
    final Widget content = switch (auth.status) {
      AuthStatus.checking => const BrandedHome(),
      AuthStatus.unauthenticated => const LoginScreen(),
      AuthStatus.authenticated => RoleRouter(user: auth.user!),
    };

    if (_update == null) return content;
    return Stack(
      children: [
        content,
        Align(
          alignment: Alignment.topCenter,
          child: UpdateBanner(update: _update!, onDismiss: () => setState(() => _update = null)),
        ),
      ],
    );
  }
}
