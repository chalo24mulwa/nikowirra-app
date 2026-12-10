import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import '../auth/auth_controller.dart';
import '../saved_professionals/saved_professionals_repository.dart';
import 'models.dart';
import 'professional_profile_repository.dart';

/// Public professional profile detail screen, reachable by tapping a result
/// in the "Find Professionals" list or the locations browser.
class ProfessionalProfileScreen extends StatefulWidget {
  final String professionalId;
  const ProfessionalProfileScreen({super.key, required this.professionalId});

  @override
  State<ProfessionalProfileScreen> createState() => _ProfessionalProfileScreenState();
}

class _ProfessionalProfileScreenState extends State<ProfessionalProfileScreen> {
  ProfessionalProfileDetail? _profile;
  bool _loading = true;
  bool _loadError = false;

  // Bookmark toggle — customer-only, mirrors the website's
  // SaveProfessionalButton-equivalent (the Bookmark icon on
  // HireProfessionalCard.tsx).
  bool get _isCustomer => AuthController.instance.user?.role == 'CUSTOMER';
  bool _saved = false;
  bool _savingToggle = false;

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
      final profile = await ProfessionalProfileRepository.instance.getProfile(widget.professionalId);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
      if (_isCustomer) _loadSavedState();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  // Best-effort only — if this fails the bookmark just starts unfilled,
  // it never blocks the profile itself from showing.
  Future<void> _loadSavedState() async {
    try {
      final saved = await SavedProfessionalsRepository.instance.list();
      if (!mounted) return;
      setState(() {
        _saved = saved.any((s) => s.professionalId == widget.professionalId);
      });
    } catch (_) {
      // Leave _saved as-is.
    }
  }

  Future<void> _toggleSave() async {
    final wasSaved = _saved;
    setState(() {
      _saved = !wasSaved;
      _savingToggle = true;
    });
    try {
      if (wasSaved) {
        await SavedProfessionalsRepository.instance.unsave(widget.professionalId);
      } else {
        await SavedProfessionalsRepository.instance.save(widget.professionalId);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saved = wasSaved);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update saved professionals. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _savingToggle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(
        title: _profile?.name ?? 'Professional',
        actions: [
          if (_isCustomer && !_loading && !_loadError)
            IconButton(
              tooltip: _saved ? 'Remove from saved' : 'Save professional',
              onPressed: _savingToggle ? null : _toggleSave,
              icon: Icon(
                _saved ? LucideIcons.bookmark : LucideIcons.bookmarkPlus,
                color: _saved ? WirraColors.orange : null,
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError
              ? LoadErrorView(onRetry: _load)
              : _buildContent(context, _profile!),
    );
  }

  Widget _buildContent(BuildContext context, ProfessionalProfileDetail p) {
    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: Text(p.name, style: textTheme.titleMedium?.copyWith(fontSize: 18))),
                          if (p.verified) const Padding(padding: EdgeInsets.only(left: 6), child: WirraVerifiedBadge()),
                        ],
                      ),
                    ),
                    WirraStatusPill(isOnline: p.isOnline),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(LucideIcons.mapPin, size: 14, color: WirraColors.navyAlpha(0.5)),
                    const SizedBox(width: 4),
                    Text('${p.county}${p.town != null ? ', ${p.town}' : ''}', style: textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(LucideIcons.star, size: 14, color: WirraColors.gold),
                    const SizedBox(width: 4),
                    Text(
                      p.verified
                          ? '5.0${p.ratingCount > 0 ? ' (${p.ratingCount} review${p.ratingCount == 1 ? '' : 's'})' : ''}'
                          : p.ratingCount > 0
                              ? '${p.ratingAvg.toStringAsFixed(1)} (${p.ratingCount} review${p.ratingCount == 1 ? '' : 's'})'
                              : 'No reviews yet',
                      style: textTheme.bodySmall,
                    ),
                    if (p.experienceYears != null) ...[
                      const SizedBox(width: 12),
                      Icon(LucideIcons.briefcase, size: 14, color: WirraColors.navyAlpha(0.5)),
                      const SizedBox(width: 4),
                      Text('${p.experienceYears} yr${p.experienceYears == 1 ? '' : 's'} experience', style: textTheme.bodySmall),
                    ],
                  ],
                ),
                if (p.availabilityType != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.clock, size: 14, color: WirraColors.navyAlpha(0.5)),
                      const SizedBox(width: 4),
                      Text(_availabilityLabel(p.availabilityType!), style: textTheme.bodySmall),
                    ],
                  ),
                ],
                if (p.bio != null && p.bio!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(p.bio!, style: textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          if (p.categories.isNotEmpty) ..._section(
            context,
            title: 'Services',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: p.categories.map((c) => WirraTagChip(label: c.name)).toList(),
            ),
          ),
          if (p.specializations.isNotEmpty) ..._section(
            context,
            title: 'Specializations',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: p.specializations.map((s) => WirraTagChip(label: s.name)).toList(),
            ),
          ),
          if (p.credentials.isNotEmpty) ..._section(
            context,
            title: 'Credentials',
            child: Column(
              children: p.credentials
                  .map(
                    (c) => WirraCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      onTap: () => launchUrl(Uri.parse(c.fileUrl), mode: LaunchMode.externalApplication),
                      child: Row(
                        children: [
                          Icon(LucideIcons.fileCheck, size: 18, color: WirraColors.orange),
                          const SizedBox(width: 10),
                          Expanded(child: Text(c.title, style: textTheme.bodyMedium)),
                          Icon(LucideIcons.externalLink, size: 16, color: WirraColors.navyAlpha(0.4)),
                        ],
                      ),
                    ),
                  )
                  .map((w) => Padding(padding: const EdgeInsets.only(bottom: 8), child: w))
                  .toList(),
            ),
          ),
          if (p.portfolioPhotos.isNotEmpty) ..._section(
            context,
            title: 'Portfolio',
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: p.portfolioPhotos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final photo = p.portfolioPhotos[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    photo.url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: WirraColors.navyAlpha(0.05),
                      child: Icon(LucideIcons.image, color: WirraColors.navyAlpha(0.3)),
                    ),
                  ),
                );
              },
            ),
          ),
          ..._section(
            context,
            title: 'Reviews',
            child: p.reviews.isEmpty
                ? Text('No reviews yet.', style: textTheme.bodySmall)
                : Column(
                    children: p.reviews
                        .map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: WirraCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Row(
                                        children: List.generate(
                                          5,
                                          (i) => Icon(
                                            LucideIcons.star,
                                            size: 14,
                                            color: i < r.rating ? WirraColors.gold : WirraColors.navyAlpha(0.15),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(r.customerName ?? 'Customer', style: textTheme.bodySmall),
                                    ],
                                  ),
                                  if (r.comment != null && r.comment!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(r.comment!, style: textTheme.bodyMedium),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(BuildContext context, {required String title, required Widget child}) => [
        const SizedBox(height: 20),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        child,
      ];

  String _availabilityLabel(String availabilityType) => switch (availabilityType) {
        'CASUAL' => 'Casual availability',
        'HOURLY' => 'Available hourly',
        'DAILY' => 'Available daily',
        'PER_JOB' => 'Available per job',
        'CONTRACT' => 'Available on contract',
        _ => availabilityType,
      };
}
