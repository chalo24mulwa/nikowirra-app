import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/widgets/wirra_dashboard_shell.dart';
import '../../shared/widgets/wirra_nav_item.dart';
import '../affiliate/affiliate_screen.dart';
import '../agency/agency_profile_screen.dart';
import '../auth/session_user.dart';
import '../bookings/bookings_screen.dart';
import 'customer_overview_screen.dart';
import '../hiring_requests/hire_workers_screen.dart';
import '../hiring_requests/my_hiring_requests_screen.dart';
import '../locations/locations_screen.dart';
import '../messaging/messages_screen.dart';
import '../requests/create_request_screen.dart';
import '../requests/models.dart';
import '../requests/my_requests_screen.dart';
import '../requests/requests_repository.dart';
import '../saved_professionals/saved_professionals_screen.dart';
import '../search/find_professionals_screen.dart';
import '../services/services_screen.dart';
import '../settings/settings_screen.dart';
import '../wallet/wallet_screen.dart';

/// Polls for newly-arrived quotations every 5s, matching the website's own
/// QuotationPopupAlert component, and shows the same accept/decline popup.
/// Nav items mirror the website's customerLinks in
/// src/app/dashboard/layout.tsx.
class CustomerDashboardScreen extends StatefulWidget {
  final SessionUser user;
  const CustomerDashboardScreen({super.key, required this.user});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  final _myRequestsKey = GlobalKey<MyRequestsScreenState>();
  Timer? _popupPoller;
  bool _showingPopup = false;

  @override
  void initState() {
    super.initState();
    _popupPoller = Timer.periodic(const Duration(seconds: 5), (_) => _checkPopups());
  }

  @override
  void dispose() {
    _popupPoller?.cancel();
    super.dispose();
  }

  Future<void> _checkPopups() async {
    if (_showingPopup || !mounted) return;
    try {
      final popups = await RequestsRepository.instance.pendingPopups();
      for (final q in popups) {
        if (!mounted) return;
        await _showPopup(q);
      }
    } catch (_) {
      // Silent — this is a background nice-to-have, not a critical path.
    }
  }

  Future<void> _showPopup(Quotation q) async {
    _showingPopup = true;
    final accept = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('New quotation received'),
        content: Text('${q.professionalName ?? 'A professional'} quoted ${q.priceLabel}.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Decline')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Accept')),
        ],
      ),
    );
    _showingPopup = false;
    if (accept == null) return;
    try {
      if (accept) {
        await RequestsRepository.instance.acceptQuotation(q.id);
      } else {
        await RequestsRepository.instance.declineQuotation(q.id);
      }
      _myRequestsKey.currentState?.refresh();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isCompany = widget.user.accountKind == 'COMPANY';
    final items = <WirraNavItem>[
      WirraNavItem(
        label: 'Overview',
        icon: LucideIcons.layoutDashboard,
        builder: (_) => CustomerOverviewScreen(user: widget.user),
      ),
      WirraNavItem(
        label: 'My Requests',
        icon: LucideIcons.clipboardList,
        builder: (_) => MyRequestsScreen(key: _myRequestsKey),
      ),
      WirraNavItem(label: 'Find Professionals', icon: LucideIcons.search, builder: (_) => const FindProfessionalsScreen()),
      WirraNavItem(
        label: isCompany ? 'Hire Workers' : 'Hire',
        icon: LucideIcons.briefcase,
        builder: (_) => const HireWorkersScreen(),
      ),
      WirraNavItem(
        label: 'My Hiring Requests',
        icon: LucideIcons.clipboardList,
        builder: (_) => const MyHiringRequestsScreen(),
      ),
      WirraNavItem(label: 'Browse Services', icon: LucideIcons.briefcase, builder: (_) => const ServicesScreen()),
      WirraNavItem(label: 'Browse Locations', icon: LucideIcons.mapPin, builder: (_) => const LocationsScreen()),
      WirraNavItem(label: 'My Bookings', icon: LucideIcons.listChecks, builder: (_) => const BookingsScreen()),
      WirraNavItem(
        label: 'Saved Professionals',
        icon: LucideIcons.bookmark,
        builder: (_) => const SavedProfessionalsScreen(),
      ),
      WirraNavItem(label: 'Messages', icon: LucideIcons.messageCircle, builder: (_) => const MessagesScreen()),
      WirraNavItem(label: 'WIRRA Coins Wallet', icon: LucideIcons.wallet, builder: (_) => const WalletScreen()),
      WirraNavItem(label: 'Affiliate', icon: LucideIcons.megaphone, builder: (_) => const AffiliateScreen()),
      if (isCompany)
        WirraNavItem(label: 'Company Profile', icon: LucideIcons.building2, builder: (_) => const AgencyProfileScreen()),
      WirraNavItem(label: 'Account Settings', icon: LucideIcons.settings, builder: (_) => const SettingsScreen()),
    ];

    return WirraDashboardShell(
      userName: widget.user.name,
      roleLabel: 'Customer',
      items: items,
      headerAction: _NewRequestButton(onCreated: () => _myRequestsKey.currentState?.refresh()),
      switchTo: 'PROFESSIONAL',
    );
  }
}

/// Persistent "+ New Request" action, matching the website's dashboard
/// header button on every Customer dashboard page (src/app/dashboard/layout.tsx).
class _NewRequestButton extends StatelessWidget {
  final VoidCallback onCreated;
  const _NewRequestButton({required this.onCreated});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () async {
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateRequestScreen()));
        onCreated();
      },
      icon: const Icon(Icons.add, size: 18),
      label: const Text('New Request'),
    );
  }
}
