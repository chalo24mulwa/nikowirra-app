import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../features/auth/auth_controller.dart';
import 'wirra_card.dart';
import 'wirra_live_chat_button.dart';
import 'wirra_nav_item.dart';

/// Replaces the old TabBar-only DashboardScaffold with the website's actual
/// dashboard layout (src/app/dashboard/layout.tsx): a fixed-width left
/// sidebar with icon+label nav links above a width breakpoint, collapsing
/// to a horizontally-scrollable single-row nav strip below it — so Android
/// phones and Windows desktops each naturally get the same two layouts the
/// website itself uses at those breakpoints.
const double kWirraSidebarBreakpoint = 900;

class WirraDashboardShell extends StatefulWidget {
  final String userName;
  final String roleLabel;
  final List<WirraNavItem> items;
  final int initialIndex;
  final Widget? headerAction;

  const WirraDashboardShell({
    super.key,
    required this.userName,
    required this.roleLabel,
    required this.items,
    this.initialIndex = 0,
    this.headerAction,
  });

  @override
  State<WirraDashboardShell> createState() => _WirraDashboardShellState();
}

class _WirraDashboardShellState extends State<WirraDashboardShell> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > kWirraSidebarBreakpoint;
        return Stack(
          children: [
            Scaffold(
              appBar: wide
                  ? null
                  : AppBar(
                      title: Text('Hi, ${widget.userName.split(' ').first}'),
                      actions: [
                        if (widget.headerAction != null) widget.headerAction!,
                        IconButton(
                          icon: const Icon(LucideIcons.logOut),
                          tooltip: 'Log out',
                          onPressed: () => AuthController.instance.logout(),
                        ),
                      ],
                    ),
              body: SafeArea(
                child: wide ? _wideLayout(context) : _narrowLayout(context),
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

  Widget _narrowLayout(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [for (var i = 0; i < widget.items.length; i++) _navChip(i)]),
          ),
        ),
        const Divider(height: 1),
        Expanded(child: widget.items[_index].builder(context)),
      ],
    );
  }

  Widget _sidebarContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const Divider(height: 24),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => AuthController.instance.logout(),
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
          onTap: () => setState(() => _index = i),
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

  Widget _navChip(int i) {
    final item = widget.items[i];
    final selected = i == _index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: selected ? WirraColors.navyAlpha(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => setState(() => _index = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(item.icon, size: 15, color: selected ? WirraColors.navy : WirraColors.navyAlpha(0.6)),
              const SizedBox(width: 6),
              Text(item.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: selected ? WirraColors.navy : WirraColors.navyAlpha(0.6),
                  )),
            ]),
          ),
        ),
      ),
    );
  }
}
