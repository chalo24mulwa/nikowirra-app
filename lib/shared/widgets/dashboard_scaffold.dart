import 'package:flutter/material.dart';
import '../../features/dashboard/role_router.dart';
import 'wirra_app_bar.dart';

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
      appBar: WirraAppBar(
        title: title,
        actions: [
          ...?actions,
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => logoutToHome(context),
          ),
        ],
        bottom: bottom,
      ),
      // On a wide desktop window, phone-shaped lists/cards stretched
      // edge-to-edge look broken, so content is centered with a sane max
      // width past the "tablet" breakpoint. Narrower windows (and Android)
      // are unaffected — this only ever adds margins, never shrinks content.
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <= 820) return body;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: body,
            ),
          );
        },
      ),
      floatingActionButton: floatingActionButton,
    );
    if (tabCount > 0) {
      return DefaultTabController(length: tabCount, child: scaffold);
    }
    return scaffold;
  }
}
