import 'package:flutter/material.dart';
import '../../features/auth/auth_controller.dart';

/// Shared app-bar + logout action for every role's dashboard shell.
/// Optionally wraps the Scaffold in a DefaultTabController when [tabCount]
/// is set, so each dashboard can lay out its own TabBar/TabBarView.
class DashboardScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final int tabCount;
  final Widget? floatingActionButton;

  const DashboardScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.tabCount = 0,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...?actions,
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => AuthController.instance.logout(),
          ),
        ],
        bottom: bottom,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
    if (tabCount > 0) {
      return DefaultTabController(length: tabCount, child: scaffold);
    }
    return scaffold;
  }
}
