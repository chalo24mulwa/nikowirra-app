import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import 'affiliate_repository.dart';
import 'models.dart';

/// Payouts list: GET /api/affiliates/me/payouts.
class AffiliatePayoutsTab extends StatefulWidget {
  const AffiliatePayoutsTab({super.key});

  @override
  State<AffiliatePayoutsTab> createState() => _AffiliatePayoutsTabState();
}

class _AffiliatePayoutsTabState extends State<AffiliatePayoutsTab> {
  List<AffiliatePayout>? _payouts;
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
      final payouts = await AffiliateRepository.instance.payouts();
      if (!mounted) return;
      setState(() {
        _payouts = payouts;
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

    final payouts = _payouts ?? const <AffiliatePayout>[];
    if (payouts.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Icon(LucideIcons.wallet, size: 36, color: WirraColors.navyAlpha(0.3)),
            const SizedBox(height: 12),
            Center(child: Text('No payouts yet', style: TextStyle(color: WirraColors.navyAlpha(0.6)))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: payouts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = payouts[i];
          return WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.wallet, size: 18, color: WirraColors.orange),
                    const SizedBox(width: 8),
                    Text('KSh ${p.amount}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const Spacer(),
                    WirraTagChip(label: p.method == 'MPESA' ? 'M-Pesa' : 'Manual'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${p.commissionCount} commission${p.commissionCount == 1 ? '' : 's'} · ${_formatDate(p.createdAt)}',
                  style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6)),
                ),
                if (p.receiptNumber?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text('Receipt: ${p.receiptNumber}', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                ],
                if (p.note?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(p.note!, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime d) {
    final local = d.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }
}
