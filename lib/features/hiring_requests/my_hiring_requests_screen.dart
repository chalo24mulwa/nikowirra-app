import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../wallet/wallet_repository.dart';
import 'hire_workers_screen.dart';
import 'hiring_requests_repository.dart';
import 'models.dart';
import 'widgets/hiring_fee_topup_dialog.dart';

/// Lists the customer's own hiring requests (job postings sent to one or
/// more professionals), with cancel/close/resume actions where the website
/// allows them — see HiringRequestsList.tsx/HiringRequestDetail.tsx, which
/// only expose "Close"/"Cancel" while a request is SENT or
/// PENDING_FUNDING. "Resume" (retry dispatch after a top-up) isn't a
/// standalone website button — there it only happens inline right after
/// creating a request that came back underfunded — but the API supports it
/// for any PENDING_FUNDING request, so it's surfaced here too, letting a
/// customer come back later and finish sending an invitation they backed
/// out of funding before.
class MyHiringRequestsScreen extends StatefulWidget {
  const MyHiringRequestsScreen({super.key});

  @override
  State<MyHiringRequestsScreen> createState() => MyHiringRequestsScreenState();
}

class MyHiringRequestsScreenState extends State<MyHiringRequestsScreen> {
  List<HiringRequest> _requests = [];
  bool _loading = true;
  bool _loadError = false;
  final Set<String> _actingIds = {};

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    try {
      final requests = await HiringRequestsRepository.instance.list();
      if (!mounted) return;
      setState(() {
        _requests = requests;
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

  Future<void> _openHire() async {
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const HireWorkersScreen()),
    );
    if (sent == true) refresh();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _cancel(HiringRequest r) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel hiring request?'),
        content: Text('This withdraws the invitation for "${r.jobTitle}" from everyone who hasn\'t responded yet.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('No, keep it')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Cancel request')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _actingIds.add(r.id));
    try {
      await HiringRequestsRepository.instance.cancel(r.id);
      await refresh();
    } on DioException catch (e) {
      _showError(ApiException.fromDioError(e).message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _actingIds.remove(r.id));
    }
  }

  Future<void> _close(HiringRequest r) async {
    setState(() => _actingIds.add(r.id));
    try {
      await HiringRequestsRepository.instance.close(r.id);
      await refresh();
    } on DioException catch (e) {
      _showError(ApiException.fromDioError(e).message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _actingIds.remove(r.id));
    }
  }

  Future<void> _resume(HiringRequest r) async {
    setState(() => _actingIds.add(r.id));
    try {
      final wallet = await WalletRepository.instance.summary();
      if (wallet.balance < r.feeAmount) {
        if (!mounted) return;
        final funded = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => HiringFeeTopUpDialog(requiredAmount: r.feeAmount, walletBalance: wallet.balance),
        );
        if (funded != true) return;
      }
      await HiringRequestsRepository.instance.resume(r.id);
      await refresh();
    } on DioException catch (e) {
      _showError(ApiException.fromDioError(e).message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _actingIds.remove(r.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WirraAppBar(
        title: 'My Hiring Requests',
        actions: [
          IconButton(onPressed: _openHire, icon: const Icon(LucideIcons.userPlus), tooltip: 'Hire workers'),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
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
              child: Column(
                children: [
                  Icon(LucideIcons.briefcase, size: 36, color: WirraColors.navyAlpha(0.3)),
                  const SizedBox(height: 12),
                  const Text(
                    "You haven't sent any hiring requests yet",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Browse professionals and send a hiring invitation with the job details.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: WirraColors.navyAlpha(0.6), fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  WirraButton(label: 'Hire workers', icon: LucideIcons.userPlus, onPressed: _openHire),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final r = _requests[index];
          final acting = _actingIds.contains(r.id);
          return WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(r.jobTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    _StatusBadge(status: r.status),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(LucideIcons.mapPin, size: 13, color: WirraColors.navyAlpha(0.45)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${r.workLocationTown != null && r.workLocationTown!.isNotEmpty ? '${r.workLocationTown}, ' : ''}'
                        '${r.workLocationCounty} · ${r.employmentType == 'CONTRACT' ? 'Contract' : 'Permanent'}',
                        style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text('${r.recipients.length} invited', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
                    Text('${r.acceptedCount} accepted', style: const TextStyle(fontSize: 12, color: Color(0xFF15803D))),
                    Text('${r.declinedCount} declined', style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626))),
                    Text('${r.pendingCount} pending', style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.6))),
                  ],
                ),
                if (r.chargeProcessed) ...[
                  const SizedBox(height: 6),
                  Text(
                    'KSh ${r.feeAmount} charged',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: WirraColors.orange),
                  ),
                ],
                if (r.canCancelOrClose) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (r.canResume) ...[
                        Expanded(
                          child: WirraButton(
                            label: acting ? 'Working…' : 'Resume',
                            onPressed: acting ? null : () => _resume(r),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: WirraButton(
                          label: 'Close',
                          variant: WirraButtonVariant.ghost,
                          onPressed: acting ? null : () => _close(r),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: WirraButton(
                          label: 'Cancel',
                          variant: WirraButtonVariant.ghost,
                          onPressed: acting ? null : () => _cancel(r),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Small colored status pill matching the website's STATUS_STYLES map in
/// HiringRequestsList.tsx. Visually consistent with WirraStatusPill/
/// WirraTagChip but for the request's lifecycle status rather than an
/// online/offline flag, which WirraStatusPill is hard-coded to.
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (status) {
      case 'SENT':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1D4ED8);
        break;
      case 'PENDING_FUNDING':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        break;
      case 'CANCELLED':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        break;
      case 'CLOSED':
        bg = WirraColors.navyAlpha(0.1);
        fg = WirraColors.navyAlpha(0.5);
        break;
      case 'EXPIRED':
        bg = WirraColors.navyAlpha(0.1);
        fg = WirraColors.navyAlpha(0.4);
        break;
      default: // DRAFT
        bg = WirraColors.navyAlpha(0.05);
        fg = WirraColors.navyAlpha(0.5);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
