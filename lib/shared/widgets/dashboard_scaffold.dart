import 'package:flutter/material.dart';
import '../../features/auth/auth_controller.dart';

/// Shared app-bar + logout action for every role's dashboard shell.
class DashboardScaffold extends StatelessWidget {
  final String title;
  final Widget body;

  const DashboardScaffold({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => AuthController.instance.logout(),
          ),
        ],
      ),
      body: body,
    );
  }
}
