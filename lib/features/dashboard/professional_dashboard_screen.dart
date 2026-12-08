import 'package:flutter/material.dart';
import '../../shared/widgets/dashboard_scaffold.dart';
import '../auth/session_user.dart';

/// Phase 2 placeholder: proves login/role-routing works end to end. Real
/// features (online toggle, invitations, nearby requests, messaging) land
/// in Phase 3.
class ProfessionalDashboardScreen extends StatelessWidget {
  final SessionUser user;
  const ProfessionalDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DashboardScaffold(
      title: 'Hi, ${user.name.split(' ').first}',
      body: const Center(child: Text('Professional dashboard — coming in Phase 3')),
    );
  }
}
