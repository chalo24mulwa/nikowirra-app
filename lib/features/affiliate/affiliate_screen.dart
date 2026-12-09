import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import 'affiliate_apply_form.dart';
import 'affiliate_campaigns_tab.dart';
import 'affiliate_overview_tab.dart';
import 'affiliate_payouts_tab.dart';
import 'affiliate_referrals_tab.dart';
import 'affiliate_repository.dart';
import 'affiliate_resources_tab.dart';
import 'models.dart';

/// Entry point for the affiliate feature area. Loads GET /api/affiliates/me
/// and, depending on the result, shows:
///  - a load-error view, for a genuine failure (offline, 5xx);
///  - the apply form, when the account doesn't have an affiliate profile
///    yet (surfaced as [NotAnAffiliateException] by the repository);
///  - the overview/referrals/campaigns/payouts/resources tabs, once there
///    is an affiliate profile to show (any status — pending, approved,
///    rejected or suspended all render inside the overview tab).
///
/// This widget renders body content only (no Scaffold/AppBar of its own) —
/// the surrounding per-role navigation shell is wired up separately.
class AffiliateScreen extends StatefulWidget {
  const AffiliateScreen({super.key});

  @override
  State<AffiliateScreen> createState() => _AffiliateScreenState();
}

class _AffiliateScreenState extends State<AffiliateScreen> {
  bool _loading = true;
  bool _loadError = false;
  bool _isAffiliate = false;
  AffiliateMe? _me;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final me = await AffiliateRepository.instance.me();
      if (!mounted) return;
      setState(() {
        _me = me;
        _isAffiliate = true;
        _loading = false;
      });
    } on NotAnAffiliateException {
      if (!mounted) return;
      setState(() {
        _isAffiliate = false;
        _me = null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _load);
    if (!_isAffiliate) return AffiliateApplyForm(onApplied: _load);

    final me = _me!;
    return DefaultTabController(
      length: 5,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              isScrollable: true,
              labelColor: WirraColors.navy,
              unselectedLabelColor: WirraColors.navyAlpha(0.5),
              indicatorColor: WirraColors.orange,
              tabs: const [
                Tab(icon: Icon(LucideIcons.layoutDashboard, size: 18), text: 'Overview'),
                Tab(icon: Icon(LucideIcons.link2, size: 18), text: 'Referrals'),
                Tab(icon: Icon(LucideIcons.megaphone, size: 18), text: 'Campaigns'),
                Tab(icon: Icon(LucideIcons.wallet, size: 18), text: 'Payouts'),
                Tab(icon: Icon(LucideIcons.gift, size: 18), text: 'Resources'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              children: [
                RefreshIndicator(onRefresh: _load, child: AffiliateOverviewTab(me: me)),
                const AffiliateReferralsTab(),
                const AffiliateCampaignsTab(),
                const AffiliatePayoutsTab(),
                AffiliateResourcesTab(referralCode: me.affiliate.referralCode),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
