import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import 'affiliate_repository.dart';
import 'models.dart';

/// Marketing resources tab: mirrors the website's AffiliateResources.tsx —
/// a referral link generator (optionally tagged to a campaign), ready-to-
/// post captions and the brand colors. The referral code is passed down
/// from the parent screen's already-loaded GET /api/affiliates/me; the
/// campaign list is fetched here, same as the website's own useSWR call.
class AffiliateResourcesTab extends StatefulWidget {
  final String? referralCode;
  const AffiliateResourcesTab({super.key, required this.referralCode});

  @override
  State<AffiliateResourcesTab> createState() => _AffiliateResourcesTabState();
}

class _AffiliateResourcesTabState extends State<AffiliateResourcesTab> {
  List<AffiliateCampaign> _campaigns = [];
  String? _campaignSlug;
  int? _copiedIndex; // -1 for the link itself, otherwise a caption index

  @override
  void initState() {
    super.initState();
    AffiliateRepository.instance.campaigns().then((c) {
      if (mounted) setState(() => _campaigns = c);
    }).catchError((_) {
      // Resources still work without campaigns (just the general link).
    });
  }

  String get _link {
    final code = widget.referralCode;
    if (code == null || code.isEmpty) return '';
    final base = '$kApiBaseUrl/r/$code';
    final slug = _campaignSlug;
    return (slug != null && slug.isNotEmpty) ? '$base?c=$slug' : base;
  }

  List<_Caption> get _captions {
    final link = _link.isEmpty ? 'your-link' : _link;
    return [
      _Caption(
        'WhatsApp',
        'Need a trusted fundi, electrician, plumber or cleaner near you? 🇰🇪 I use WIRRA to find verified professionals in minutes. Try it here: $link',
      ),
      _Caption(
        'Facebook',
        'Looking for a reliable professional for your next job? WIRRA connects you with verified, rated professionals across Kenya — plumbing, electrical, cleaning, carpentry and more. Sign up here: $link',
      ),
      _Caption(
        'Instagram',
        'Trusted professionals, one tap away 🛠️ Join WIRRA and get matched with verified fundis near you. Link in bio or tap here: $link',
      ),
      _Caption(
        'TikTok',
        'POV: you needed a plumber at 9pm and WIRRA found you a verified one in minutes 😅 Try it yourself: $link',
      ),
    ];
  }

  void _copy(String text, int index) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() => _copiedIndex = index);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedIndex = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final captions = _captions;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        WirraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Generate a campaign link', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Tag your link to a campaign so its performance shows up separately on your dashboard.',
                style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _campaignSlug,
                decoration: const InputDecoration(labelText: 'Campaign'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('No campaign — general link')),
                  for (final c in _campaigns) DropdownMenuItem<String?>(value: c.slug, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _campaignSlug = v),
              ),
              const SizedBox(height: 12),
              SelectableText(
                _link.isEmpty ? 'Your referral code will appear here once approved.' : _link,
                style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.8)),
              ),
              const SizedBox(height: 12),
              WirraButton(
                label: _copiedIndex == -1 ? 'Copied!' : 'Copy link',
                icon: _copiedIndex == -1 ? LucideIcons.check : LucideIcons.copy,
                onPressed: _link.isEmpty ? null : () => _copy(_link, -1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Ready-to-post captions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Your link is already inserted — copy and post.',
          style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < captions.length; i++) ...[
          WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      captions[i].platform.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: WirraColors.orange,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _copy(captions[i].text, i),
                      child: Row(
                        children: [
                          Icon(
                            _copiedIndex == i ? LucideIcons.check : LucideIcons.copy,
                            size: 13,
                            color: WirraColors.navyAlpha(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _copiedIndex == i ? 'Copied' : 'Copy',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: WirraColors.navyAlpha(0.6)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(captions[i].text, style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.8))),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        Text('Brand colors', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: const [
            _BrandColor(name: 'Navy', color: WirraColors.navy),
            _BrandColor(name: 'Orange', color: WirraColors.orange),
            _BrandColor(name: 'Gold', color: WirraColors.gold),
          ],
        ),
      ],
    );
  }
}

class _Caption {
  final String platform;
  final String text;
  _Caption(this.platform, this.text);
}

class _BrandColor extends StatelessWidget {
  final String name;
  final Color color;
  const _BrandColor({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.black12)),
        ),
        const SizedBox(width: 6),
        Text(name, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
      ],
    );
  }
}
