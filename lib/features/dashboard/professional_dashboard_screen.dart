import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_dashboard_shell.dart';
import '../../shared/widgets/wirra_go_online_toggle.dart';
import '../../shared/widgets/wirra_nav_item.dart';
import '../affiliate/affiliate_screen.dart';
import '../agency/agency_profile_screen.dart';
import '../agency/workers_screen.dart';
import '../auth/session_user.dart';
import '../bookings/bookings_screen.dart';
import '../hiring/hiring_invitations_screen.dart';
import '../messaging/messages_screen.dart';
import '../requests/nearby_requests_screen.dart';
import '../settings/settings_screen.dart';
import '../subscription/subscription_screen.dart';
import '../wallet/wallet_screen.dart';

/// Nav items mirror the website's professionalLinks in
/// src/app/dashboard/layout.tsx, including the Company-only Worker
/// Management / Agency Profile entries.
class ProfessionalDashboardScreen extends StatelessWidget {
  final SessionUser user;
  const ProfessionalDashboardScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isCompany = user.accountKind == 'COMPANY';
    final items = <WirraNavItem>[
      WirraNavItem(label: 'Nearby Requests', icon: LucideIcons.clipboardList, builder: (_) => const NearbyRequestsScreen()),
      WirraNavItem(label: 'Hiring Invitations', icon: LucideIcons.mail, builder: (_) => const HiringInvitationsScreen()),
      WirraNavItem(label: 'My Bookings', icon: LucideIcons.listChecks, builder: (_) => const BookingsScreen()),
      WirraNavItem(label: 'Messages', icon: LucideIcons.messageCircle, builder: (_) => const MessagesScreen()),
      WirraNavItem(label: 'Subscription', icon: LucideIcons.wallet, builder: (_) => const SubscriptionScreen()),
      WirraNavItem(label: 'WIRRA Coins Wallet', icon: LucideIcons.wallet, builder: (_) => const WalletScreen()),
      WirraNavItem(label: 'Affiliate', icon: LucideIcons.megaphone, builder: (_) => const AffiliateScreen()),
      if (isCompany) WirraNavItem(label: 'Worker Management', icon: LucideIcons.users, builder: (_) => const WorkersScreen()),
      if (isCompany)
        WirraNavItem(label: 'Agency Profile', icon: LucideIcons.building2, builder: (_) => const AgencyProfileScreen()),
      WirraNavItem(label: 'Account Settings', icon: LucideIcons.settings, builder: (_) => const SettingsScreen()),
    ];

    return WirraDashboardShell(
      userName: user.name,
      roleLabel: 'Professional',
      items: items,
      headerAction: const WirraGoOnlineToggle(),
      switchTo: 'CUSTOMER',
    );
  }
}
