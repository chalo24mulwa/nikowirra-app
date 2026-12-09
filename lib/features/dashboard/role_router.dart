import 'package:flutter/material.dart';
import '../auth/session_user.dart';
import 'affiliate_dashboard_screen.dart';
import 'customer_dashboard_screen.dart';
import 'generic_dashboard_screen.dart';
import 'professional_dashboard_screen.dart';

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
