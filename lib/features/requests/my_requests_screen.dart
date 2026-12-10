import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import '../professional_profile/professional_profile_screen.dart';
import 'models.dart';
import 'requests_repository.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => MyRequestsScreenState();
}

class MyRequestsScreenState extends State<MyRequestsScreen> {
  List<ServiceRequest> _requests = [];
  bool _loading = true;
  bool _loadError = false;
  // Keyed by request id — the list endpoint doesn't include each quotation's
  // professional rating/verified/id, so we lazily fetch the richer detail
  // the first time a request's quotations are expanded.
  final Map<String, ServiceRequest> _detail = {};
  final Set<String> _loadingDetail = {};

  Future<void> _loadDetail(String requestId) async {
    if (_detail.containsKey(requestId) || _loadingDetail.contains(requestId)) return;
    setState(() => _loadingDetail.add(requestId));
    try {
      final detail = await RequestsRepository.instance.requestDetail(requestId);
      if (!mounted) return;
      setState(() => _detail[requestId] = detail);
    } catch (_) {
      // Falls back to the list entry's quotations (name only, no profile link).
    } finally {
      if (mounted) setState(() => _loadingDetail.remove(requestId));
    }
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    try {
      final requests = await RequestsRepository.instance.myRequests();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _respond(Quotation q, bool accept) async {
    try {
      if (accept) {
        await RequestsRepository.instance.acceptQuotation(q.id);
      } else {
        await RequestsRepository.instance.declineQuotation(q.id);
      }
      _detail.remove(q.requestId);
      await refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: refresh);
    if (_requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 60),
            WirraCard(
              dashed: true,
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(LucideIcons.clipboardList, size: 32, color: WirraColors.navyAlpha(0.3)),
                  const SizedBox(height: 12),
                  Text("No service requests yet.", style: TextStyle(color: WirraColors.navyAlpha(0.6))),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          final r = _requests[index];
          final detail = _detail[r.id];
          final quotations = detail?.quotations ?? r.quotations;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WirraCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  onExpansionChanged: (expanded) {
                    if (expanded) _loadDetail(r.id);
                  },
                  title: Text(r.categoryName ?? 'Service request', style: const TextStyle(fontWeight: FontWeight.w600, color: WirraColors.navy)),
                  subtitle: Row(
                    children: [
                      Icon(LucideIcons.mapPin, size: 12, color: WirraColors.navyAlpha(0.5)),
                      const SizedBox(width: 4),
                      Text(r.county, style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5))),
                      const SizedBox(width: 8),
                      WirraTagChip(label: r.status.replaceAll('_', ' ')),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Align(alignment: Alignment.centerLeft, child: Text(r.description, style: TextStyle(color: WirraColors.navyAlpha(0.7)))),
                    ),
                    if (quotations.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('No quotations yet.', style: TextStyle(color: WirraColors.navyAlpha(0.5))),
                      )
                    else
                      ...quotations.map(
                        (q) => ListTile(
                          onTap: q.professionalId == null
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProfessionalProfileScreen(professionalId: q.professionalId!),
                                    ),
                                  ),
                          title: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  q.professionalName ?? 'Professional',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: q.professionalId != null ? WirraColors.orange : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (q.professionalVerified) ...[
                                const SizedBox(width: 4),
                                const WirraVerifiedBadge(size: 14),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${q.professionalId != null ? "${(q.professionalVerified ? 5.0 : q.professionalRatingAvg).toStringAsFixed(1)}★  " : ""}${q.priceLabel}${q.message != null && q.message!.isNotEmpty ? '\n${q.message}' : ''}',
                          ),
                          isThreeLine: q.message != null && q.message!.isNotEmpty,
                          trailing: q.status == 'PENDING'
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => _respond(q, true)),
                                    IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => _respond(q, false)),
                                  ],
                                )
                              : WirraTagChip(label: q.status),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
