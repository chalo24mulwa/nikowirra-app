import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_dashboard_shell.dart';
import '../../shared/widgets/wirra_nav_item.dart';
import '../affiliate/affiliate_screen.dart';
import '../auth/session_user.dart';
import '../settings/settings_screen.dart';

/// Shell for a dedicated AFFILIATE-role account. AffiliateScreen already
/// handles its own internal Overview/Referrals/Campaigns/Payouts/Resources
/// tabs, so it's the sole nav item alongside account settings.
class AffiliateDashboardScreen extends StatelessWidget {
  final SessionUser user;
  const AffiliateDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final items = <WirraNavItem>[
      WirraNavItem(label: 'Affiliate Dashboard', icon: LucideIcons.layoutDashboard, builder: (_) => const AffiliateScreen()),
      WirraNavItem(label: 'Account Settings', icon: LucideIcons.settings, builder: (_) => const SettingsScreen()),
    ];
    return WirraDashboardShell(userName: user.name, roleLabel: 'Affiliate', items: items);
  }
}
