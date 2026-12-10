import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import '../auth/session_user.dart';
import '../hiring_requests/hiring_requests_repository.dart';
import '../hiring_requests/models.dart' show HiringRequest;
import '../requests/create_request_screen.dart';
import '../requests/models.dart';
import '../requests/requests_repository.dart';
import '../wallet/models.dart' show WalletSummary;
import '../wallet/wallet_repository.dart';

/// The customer's dashboard home tab — mirrors the website's
/// src/app/dashboard/customer/page.tsx: a welcome header + "New Request"
/// CTA, four stat tiles (wallet balance, professionals hired, pending
/// offers, active service requests), then a snapshot of recent service
/// requests (or an empty state with a CTA when there are none).
class CustomerOverviewScreen extends StatefulWidget {
  final SessionUser user;
  const CustomerOverviewScreen({super.key, required this.user});

  @override
  State<CustomerOverviewScreen> createState() => _CustomerOverviewScreenState();
}

class _CustomerOverviewScreenState extends State<CustomerOverviewScreen> {
  bool _loading = true;
  bool _loadError = false;
  List<ServiceRequest> _requests = [];
  int _walletBalance = 0;
  int _hired = 0;
  int _pendingOffers = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadError = false);
    try {
      final results = await Future.wait([
        RequestsRepository.instance.myRequests(),
        WalletRepository.instance.summary(),
        HiringRequestsRepository.instance.list(),
      ]);
      final requests = results[0] as List<ServiceRequest>;
      final wallet = results[1] as WalletSummary;
      final hiringRequests = results[2] as List<HiringRequest>;
      var hired = 0;
      var pending = 0;
      for (final h in hiringRequests) {
        for (final r in h.recipients) {
          if (r.status == 'ACCEPTED') hired++;
          if (r.status == 'PENDING' || r.status == 'VIEWED') pending++;
        }
      }
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _walletBalance = wallet.balance;
        _hired = hired;
        _pendingOffers = pending;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _createRequest() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CreateRequestScreen()),
    );
    if (created == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _load);

    final isCompany = widget.user.accountKind == 'COMPANY';
    final activeRequests = _requests.where((r) => r.status != 'COMPLETED' && r.status != 'CANCELLED').length;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isCompany ? 'Company Dashboard' : 'Welcome, ${widget.user.name.split(' ').first}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: WirraColors.navy),
                ),
              ),
              WirraButton(label: 'New Request', icon: LucideIcons.plus, onPressed: _createRequest),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth > 560 ? 4 : 2;
            final tiles = [
              _StatTile(icon: LucideIcons.wallet, value: 'KSh $_walletBalance', label: isCompany ? 'Company wallet balance' : 'Wallet balance'),
              _StatTile(icon: LucideIcons.userCheck, value: '$_hired', label: 'Professionals hired'),
              _StatTile(icon: LucideIcons.clipboardList, value: '$_pendingOffers', label: 'Pending offers'),
              _StatTile(icon: LucideIcons.clipboardList, value: '$activeRequests', label: 'Active service requests'),
            ];
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: tiles,
            );
          }),
          const SizedBox(height: 24),
          const Text('My Service Requests', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: WirraColors.navy)),
          const SizedBox(height: 12),
          if (_requests.isEmpty)
            WirraCard(
              dashed: true,
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(LucideIcons.clipboardList, size: 32, color: WirraColors.navyAlpha(0.3)),
                  const SizedBox(height: 12),
                  Text("You haven't submitted any service requests yet.", textAlign: TextAlign.center, style: TextStyle(color: WirraColors.navyAlpha(0.6))),
                  const SizedBox(height: 16),
                  WirraButton(label: 'Submit your first request', onPressed: _createRequest),
                ],
              ),
            )
          else
            for (final r in _requests.take(10)) _RequestRow(r),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatTile({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return WirraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: WirraColors.orange),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: WirraColors.navy), overflow: TextOverflow.ellipsis),
          Text(label, style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.6))),
        ],
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  final ServiceRequest r;
  const _RequestRow(this.r);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WirraCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.categoryName ?? 'Service request', style: const TextStyle(fontWeight: FontWeight.w600, color: WirraColors.navy)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.mapPin, size: 12, color: WirraColors.navyAlpha(0.5)),
                      const SizedBox(width: 4),
                      Text(
                        [if (r.town != null) r.town!, r.county].join(', '),
                        style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                WirraTagChip(label: r.status.replaceAll('_', ' ')),
                const SizedBox(height: 4),
                Text('${r.quotations.length} quotation(s)', style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.5))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
