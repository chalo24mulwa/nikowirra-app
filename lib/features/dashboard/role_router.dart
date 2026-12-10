import 'package:flutter/material.dart';
import '../auth/auth_controller.dart';
import '../auth/session_user.dart';
import 'affiliate_dashboard_screen.dart';
import 'customer_dashboard_screen.dart';
import 'generic_dashboard_screen.dart';
import 'professional_dashboard_screen.dart';

/// Called after a successful login/register/verify — pushes the signed-in
/// user's dashboard, clearing the auth screens (Login/Register/Verify)
/// underneath it but keeping HomeScreen as the base of the stack, so a
/// back-press from the dashboard returns to Home rather than to a form.
void goToDashboard(BuildContext context) {
  final user = AuthController.instance.user;
  if (user == null) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => RoleRouter(user: user)),
    (route) => route.isFirst,
  );
}

/// Pops back to HomeScreen at the base of the stack — used by the WIRRA
/// logo in WirraAppBar so tapping it from anywhere returns to the homepage.
void goHome(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Logs out, then pops back to HomeScreen at the base of the stack — the
/// dashboard (and anything pushed on top of it) is reached via a pushed
/// route, not the app root, so logging out needs to navigate there itself
/// rather than relying on a root-level rebuild to swap the visible screen.
void logoutToHome(BuildContext context) {
  AuthController.instance.logout();
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Mirrors the website's own role -> dashboard routing in src/middleware.ts.
class RoleRouter extends StatelessWidget {
  final SessionUser user;
  const RoleRouter({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    switch (user.role) {
      case 'CUSTOMER':
        return CustomerDashboardScreen(user: user);
      case 'PROFESSIONAL':
        return ProfessionalDashboardScreen(user: user);
      case 'AFFILIATE':
        return AffiliateDashboardScreen(user: user);
      default:
        return GenericDashboardScreen(user: user);
    }
  }
}
