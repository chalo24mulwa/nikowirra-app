import 'package:flutter/material.dart';
import '../../shared/widgets/dashboard_scaffold.dart';
import '../auth/session_user.dart';

/// Fallback shell for ADMIN, which is intentionally web-only — every other
/// role (CUSTOMER/PROFESSIONAL/AFFILIATE) has its own dedicated dashboard.
class GenericDashboardScreen extends StatelessWidget {
  final SessionUser user;
  const GenericDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final message = user.role == 'ADMIN'
        ? 'Admin accounts are managed on the WIRRA website, not in this app.'
        : 'Hi, ${user.name.split(' ').first}! This part of NikoWirra is coming soon.';
    return DashboardScaffold(
      title: 'NikoWirra',
      body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(message, textAlign: TextAlign.center))),
    );
  }
}
