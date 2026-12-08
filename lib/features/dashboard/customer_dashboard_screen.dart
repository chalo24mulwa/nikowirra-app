import 'package:flutter/material.dart';
import '../../shared/widgets/dashboard_scaffold.dart';
import '../auth/session_user.dart';

/// Phase 2 placeholder: proves login/role-routing works end to end. Real
/// features (hiring, nearby requests, messaging, wallet) land in Phase 3.
class CustomerDashboardScreen extends StatelessWidget {
  final SessionUser user;
  const CustomerDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return DashboardScaffold(
      title: 'Hi, ${user.name.split(' ').first}',
      body: const Center(child: Text('Customer dashboard — coming in Phase 3')),
    );
  }
}
