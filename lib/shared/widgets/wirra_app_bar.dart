import 'package:flutter/material.dart';
import '../../features/dashboard/role_router.dart';

/// Shared header for every pushed screen: the automatic back button (when
/// there's somewhere to go back to) is left untouched, immediately followed
/// by the clickable WIRRA logo (tap -> back to Home) and an optional title —
/// so every page keeps the logo in its upper-left corner without losing its
/// own back navigation. Drop-in replacement for `AppBar(title: Text(...))`.
class WirraAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? leading;

  const WirraAppBar({super.key, this.title, this.actions, this.bottom, this.leading});

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;
    return AppBar(
      leading: leading,
      titleSpacing: (leading != null || hasDrawer || Navigator.of(context).canPop()) ? 0 : 16,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => goHome(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Image(image: AssetImage('assets/logo.png'), height: 28),
            ),
          ),
          if (title != null) ...[
            const SizedBox(width: 12),
            Flexible(child: Text(title!, overflow: TextOverflow.ellipsis)),
          ],
        ],
      ),
      actions: actions,
      bottom: bottom,
    );
  }
}
