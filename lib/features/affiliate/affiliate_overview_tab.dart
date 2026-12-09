import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import 'models.dart';

/// Overview tab: status, referral code, and the stats grid — straight from
/// GET /api/affiliates/me's `affiliate` + `stats` payload.
class AffiliateOverviewTab extends StatelessWidget {
  final AffiliateMe me;
  const AffiliateOverviewTab({super.key, required this.me});

  @override
  Widget build(BuildContext context) {
    final affiliate = me.affiliate;
    final stats = me.stats;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        WirraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      (affiliate.businessName?.isNotEmpty ?? false) ? affiliate.businessName! : 'Your affiliate profile',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  WirraTagChip(label: _statusLabel(affiliate.status)),
                ],
              ),
              if (affiliate.referralCode != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(LucideIcons.link2, size: 15, color: WirraColors.navyAlpha(0.5)),
                    const SizedBox(width: 6),
                    Text('Referral code', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  affiliate.referralCode!,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, letterSpacing: 0.5),
                ),
              ],
              if (affiliate.status == 'REJECTED' && (affiliate.rejectionReason?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 12),
                Text(affiliate.rejectionReason!, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ],
              if (affiliate.status == 'PENDING') ...[
                const SizedBox(height: 12),
                Text(
                  "Your application is under review. Referrals and campaigns will unlock once you're approved.",
                  style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.6)),
                ),
              ],
              if (affiliate.status == 'SUSPENDED') ...[
                const SizedBox(height: 12),
                Text(
                  'Your affiliate account is currently suspended.',
                  style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.6)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Referrals', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _StatTile(label: 'Total referrals', value: '${stats.totalReferrals}'),
            _StatTile(label: 'Eligible', value: '${stats.eligibleReferrals}'),
            _StatTile(label: 'Pending', value: '${stats.pendingReferrals}'),
            _StatTile(label: 'Ineligible', value: '${stats.ineligibleReferrals}'),
          ],
        ),
        const SizedBox(height: 10),
        WirraCard(
          child: Row(
            children: [
              Icon(LucideIcons.layoutDashboard, size: 18, color: WirraColors.orange),
              const SizedBox(width: 10),
              Text('Conversion rate', style: TextStyle(color: WirraColors.navyAlpha(0.6))),
              const Spacer(),
              Text('${stats.conversionRate}%', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Commission', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.7,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _StatTile(label: 'Total earned', value: 'KSh ${stats.commissionEarned}'),
            _StatTile(label: 'Pending', value: 'KSh ${stats.commissionPending}'),
            _StatTile(label: 'Approved', value: 'KSh ${stats.commissionApproved}'),
            _StatTile(label: 'Paid out', value: 'KSh ${stats.commissionPaid}'),
          ],
        ),
      ],
    );
  }

  String _statusLabel(String status) => switch (status) {
        'APPROVED' => 'Approved',
        'PENDING' => 'Pending review',
        'REJECTED' => 'Rejected',
        'SUSPENDED' => 'Suspended',
        _ => status,
      };
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return WirraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        ],
      ),
    );
  }
}
