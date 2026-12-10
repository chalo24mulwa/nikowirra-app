import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/dashboard/role_router.dart';
import 'wirra_app_bar.dart';
import 'wirra_card.dart';
import 'wirra_live_chat_button.dart';
import 'wirra_nav_item.dart';

/// Replaces the old TabBar-only DashboardScaffold with the website's actual
/// dashboard layout (src/app/dashboard/layout.tsx): a fixed-width left
/// sidebar with icon+label nav links above a width breakpoint, collapsing to
/// a collapsible drawer opened from an upper-left hamburger button below it
/// — so Android phones and Windows desktops each naturally get the same two
/// layouts the website itself uses at those breakpoints.
const double kWirraSidebarBreakpoint = 900;

class WirraDashboardShell extends StatefulWidget {
  final String userName;
  final String roleLabel;
  final List<WirraNavItem> items;
  final int initialIndex;
  final Widget? headerAction;

  /// When set ('CUSTOMER' or 'PROFESSIONAL'), shows a "Switch to Worker
  /// account" / "Switch to Employer account" action that flips the
  /// signed-in user's role via /api/account/switch-role, matching the
  /// website's dashboard nav.
  final String? switchTo;

  const WirraDashboardShell({
    super.key,
    required this.userName,
    required this.roleLabel,
    required this.items,
    this.initialIndex = 0,
    this.headerAction,
    this.switchTo,
  });

  @override
  State<WirraDashboardShell> createState() => _WirraDashboardShellState();
}

class _WirraDashboardShellState extends State<WirraDashboardShell> {
  late int _index = widget.initialIndex;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _switching = false;

  Future<void> _switchRole() async {
    final to = widget.switchTo;
    if (to == null || _switching) return;
    setState(() => _switching = true);
    try {
      final user = await AuthRepository.instance.switchRole(to);
      AuthController.instance.setAuthenticated(user);
      if (!mounted) return;
      goToDashboard(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > kWirraSidebarBreakpoint;
        return Stack(
          children: [
            Scaffold(
              key: _scaffoldKey,
              appBar: wide
                  ? null
                  : WirraAppBar(
                      title: 'Hi, ${widget.userName.split(' ').first}',
                      actions: [
                        if (widget.headerAction != null) widget.headerAction!,
                        IconButton(
                          icon: const Icon(LucideIcons.logOut),
                          tooltip: 'Log out',
                          onPressed: () => logoutToHome(context),
                        ),
                      ],
                    ),
              drawer: wide
                  ? null
                  : Drawer(
                      child: SafeArea(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: _sidebarContent(),
                        ),
                      ),
                    ),
              body: SafeArea(
                child: wide ? _wideLayout(context) : widget.items[_index].builder(context),
              ),
            ),
            const Positioned(bottom: 16, right: 16, child: WirraLiveChatButton()),
          ],
        );
      },
    );
  }

  Widget _wideLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 272,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            child: WirraCard(child: _sidebarContent()),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
            child: widget.items[_index].builder(context),
          ),
        ),
      ],
    );
  }

  Widget _sidebarContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => goHome(context),
          child: const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image(image: AssetImage('assets/logo.png'), height: 26),
            ),
          ),
        ),
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: WirraColors.navyAlpha(0.05), borderRadius: BorderRadius.circular(8)),
              child: Icon(LucideIcons.user, size: 18, color: WirraColors.navy),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.userName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: WirraColors.navy),
                      overflow: TextOverflow.ellipsis),
                  Text(widget.roleLabel, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                ],
              ),
            ),
          ],
        ),
        if (widget.headerAction != null) ...[
          const SizedBox(height: 10),
          widget.headerAction!,
        ],
        const SizedBox(height: 12),
        for (var i = 0; i < widget.items.length; i++) _sidebarLink(i),
        if (widget.switchTo != null) ...[
          const Divider(height: 24),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _switching ? null : _switchRole,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(children: [
                Icon(LucideIcons.repeat, size: 16, color: WirraColors.orange),
                const SizedBox(width: 8),
                Text(
                  _switching
                      ? 'Switching…'
                      : widget.switchTo == 'PROFESSIONAL'
                          ? 'Switch to Worker account'
                          : 'Switch to Employer account',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: WirraColors.orange),
                ),
              ]),
            ),
          ),
        ],
        const Divider(height: 24),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => logoutToHome(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(children: [
              Icon(LucideIcons.logOut, size: 16, color: WirraColors.navyAlpha(0.7)),
              const SizedBox(width: 8),
              Text('Log out', style: TextStyle(fontSize: 14, color: WirraColors.navyAlpha(0.7))),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _sidebarLink(int i) {
    final item = widget.items[i];
    final selected = i == _index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? WirraColors.navyAlpha(0.05) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() => _index = i);
            _scaffoldKey.currentState?.closeDrawer();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Icon(item.icon, size: 16, color: selected ? WirraColors.navy : WirraColors.navyAlpha(0.7)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(item.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selected ? WirraColors.navy : WirraColors.navyAlpha(0.7),
                    )),
              ),
            ]),
          ),
        ),
      ),
    );
  }

}
