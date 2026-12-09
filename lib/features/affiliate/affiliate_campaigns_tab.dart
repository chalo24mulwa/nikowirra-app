import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_card.dart';
import 'affiliate_repository.dart';
import 'models.dart';

/// Campaigns list: GET /api/affiliates/me/campaigns — the active campaigns
/// an affiliate can tag their referral links to.
class AffiliateCampaignsTab extends StatefulWidget {
  const AffiliateCampaignsTab({super.key});

  @override
  State<AffiliateCampaignsTab> createState() => _AffiliateCampaignsTabState();
}

class _AffiliateCampaignsTabState extends State<AffiliateCampaignsTab> {
  List<AffiliateCampaign>? _campaigns;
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
      final campaigns = await AffiliateRepository.instance.campaigns();
      if (!mounted) return;
      setState(() {
        _campaigns = campaigns;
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

    final campaigns = _campaigns ?? const <AffiliateCampaign>[];
    if (campaigns.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Icon(LucideIcons.megaphone, size: 36, color: WirraColors.navyAlpha(0.3)),
            const SizedBox(height: 12),
            Center(child: Text('No active campaigns right now', style: TextStyle(color: WirraColors.navyAlpha(0.6)))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: campaigns.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final c = campaigns[i];
          return WirraCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.megaphone, size: 20, color: WirraColors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (c.description?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 4),
                        Text(c.description!, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
