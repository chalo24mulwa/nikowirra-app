import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/role_router.dart';
import 'shared/widgets/branded_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase (push notifications) is Android-only for now — see PushService.
  if (defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
  }
  runApp(const NikoWirraApp());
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
  @override
  void initState() {
    super.initState();
    AuthController.instance.addListener(_onAuthChanged);
    AuthController.instance.bootstrap();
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
    switch (auth.status) {
      case AuthStatus.checking:
        return const BrandedHome();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return RoleRouter(user: auth.user!);
    }
  }
}
