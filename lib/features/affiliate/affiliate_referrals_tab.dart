import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import 'affiliate_repository.dart';
import 'models.dart';

/// Referrals list: GET /api/affiliates/me/referrals — masked member name,
/// membership type, campaign, status and commission.
class AffiliateReferralsTab extends StatefulWidget {
  const AffiliateReferralsTab({super.key});

  @override
  State<AffiliateReferralsTab> createState() => _AffiliateReferralsTabState();
}

class _AffiliateReferralsTabState extends State<AffiliateReferralsTab> {
  List<AffiliateReferral>? _referrals;
  bool _loading = true;
  bool _loadError = false;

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
      final referrals = await AffiliateRepository.instance.referrals();
      if (!mounted) return;
      setState(() {
        _referrals = referrals;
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

    final referrals = _referrals ?? const <AffiliateReferral>[];
    if (referrals.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Icon(LucideIcons.link2, size: 36, color: WirraColors.navyAlpha(0.3)),
            const SizedBox(height: 12),
            Center(child: Text('No referrals yet', style: TextStyle(color: WirraColors.navyAlpha(0.6)))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: referrals.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final r = referrals[i];
          return WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(r.memberName, style: const TextStyle(fontWeight: FontWeight.w600))),
                    WirraTagChip(label: _statusLabel(r.status)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(r.membershipType, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
                if (r.campaign != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.megaphone, size: 13, color: WirraColors.navyAlpha(0.4)),
                      const SizedBox(width: 4),
                      Text(r.campaign!, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(_formatDate(r.createdAt), style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.4))),
                    const Spacer(),
                    if (r.commission != null)
                      Text(
                        'KSh ${r.commission!.amount}',
                        style: TextStyle(fontWeight: FontWeight.w700, color: WirraColors.orange),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
        'ELIGIBLE' => 'Eligible',
        'PENDING' => 'Pending',
        'INELIGIBLE' => 'Ineligible',
        _ => status,
      };

  String _formatDate(DateTime d) {
    final local = d.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }
}
