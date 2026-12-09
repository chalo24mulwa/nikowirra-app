import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import '../wallet/wallet_repository.dart';
import 'models.dart';
import 'subscription_repository.dart';

/// Static plan metadata mirroring the website's PLAN_DETAILS/PLANS
/// (src/lib/constants.ts + SubscriptionPanel.tsx) — labels, blurbs and
/// credit counts are fixed product copy, not something the API returns.
class _PlanMeta {
  final String key;
  final String label;
  final String blurb;
  final int credits; // -1 means unlimited
  const _PlanMeta({required this.key, required this.label, required this.blurb, required this.credits});
}

const _plans = [
  _PlanMeta(key: 'FREE', label: 'Free', blurb: 'Try WIRRA with a handful of confirmed requests.', credits: 5),
  _PlanMeta(key: 'STANDARD', label: 'Standard', blurb: 'For professionals getting steady work.', credits: 20),
  _PlanMeta(key: 'PROFESSIONAL', label: 'Professional', blurb: 'For busy professionals who want more leads.', credits: 30),
  _PlanMeta(key: 'BUSINESS', label: 'Business', blurb: 'Unlimited confirmed bookings, fair-use applies.', credits: -1),
];

/// Professional-only plan comparison + "change plan" flow, mirroring the
/// website's /dashboard/professional/subscription page. Paying from the
/// wallet balance is tried first; if the balance is short, an M-Pesa top-up
/// for exactly the shortfall is collected and the plan change is retried.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  SubscriptionData? _data;
  bool _loading = true;
  bool _loadError = false;
  String? _switchingPlan;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loadError = false);
    try {
      final data = await SubscriptionRepository.instance.summary();
      if (!mounted) return;
      setState(() {
        _data = data;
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

  Future<void> _switchPlan(String plan) async {
    setState(() {
      _switchingPlan = plan;
      _error = null;
    });
    try {
      await SubscriptionRepository.instance.changePlan(plan);
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Switched to the ${_labelFor(plan)} plan.')),
      );
    } on PlanChangeFundingRequired catch (e) {
      final funded = await _fundShortfallAndRetry(plan, e);
      if (!funded && mounted) {
        setState(() => _error = null);
      }
    } on DioException catch (e) {
      if (mounted) setState(() => _error = ApiException.fromDioError(e).message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _switchingPlan = null);
    }
  }

  String _labelFor(String plan) => _plans.firstWhere((p) => p.key == plan, orElse: () => _plans.first).label;

  /// Shows the M-Pesa top-up dialog pre-filled with the shortfall, polls the
  /// STK push to completion (reusing WalletRepository's exact wallet-top-up
  /// pattern), then retries the plan change once funds land.
  Future<bool> _fundShortfallAndRetry(String plan, PlanChangeFundingRequired shortfall) async {
    final funded = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TopUpDialog(shortfall: shortfall),
    );
    if (funded != true) return false;
    if (!mounted) return false;

    setState(() => _switchingPlan = plan);
    try {
      await SubscriptionRepository.instance.changePlan(plan);
      await _refresh();
      if (!mounted) return true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Switched to the ${_labelFor(plan)} plan.')),
      );
      return true;
    } on PlanChangeFundingRequired catch (e) {
      if (mounted) setState(() => _error = e.message);
      return false;
    } on DioException catch (e) {
      if (mounted) setState(() => _error = ApiException.fromDioError(e).message);
      return false;
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      if (mounted) setState(() => _switchingPlan = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _refresh);

    final data = _data;
    if (data == null) return LoadErrorView(onRetry: _refresh);
    final subscription = data.subscription;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WirraCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current plan', style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.6))),
                      const SizedBox(height: 4),
                      Text(_labelFor(subscription.plan),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WirraColors.navy)),
                      const SizedBox(height: 4),
                      Text(
                        subscription.unlimited
                            ? 'Unlimited confirmed bookings (fair-use applies)'
                            : '${subscription.creditsUsed} / ${subscription.creditsLimit} credits used this period',
                        style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.6)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.wallet, size: 14, color: WirraColors.navyAlpha(0.5)),
                        const SizedBox(width: 4),
                        Text('WIRRA Coins', style: TextStyle(fontSize: 11, color: WirraColors.navyAlpha(0.5))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('KSh ${data.walletBalance.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: WirraColors.navy)),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 20),
          for (final meta in _plans) ...[
            _PlanCard(
              meta: meta,
              pricing: data.pricing[meta.key],
              promoLabel: data.subscriptionPromoLabel,
              isCurrent: subscription.plan == meta.key,
              busy: _switchingPlan == meta.key,
              anyBusy: _switchingPlan != null,
              onSwitch: () => _switchPlan(meta.key),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            'Paid plans are charged from your WIRRA Coins wallet when you switch, and start a '
            'fresh 30-day billing period. Only permanently confirmed bookings consume credits.',
            style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.4)),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final _PlanMeta meta;
  final PlanPricing? pricing;
  final String? promoLabel;
  final bool isCurrent;
  final bool busy;
  final bool anyBusy;
  final VoidCallback onSwitch;

  const _PlanCard({
    required this.meta,
    required this.pricing,
    required this.promoLabel,
    required this.isCurrent,
    required this.busy,
    required this.anyBusy,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    final price = pricing;
    final showPromo = price != null && price.promoActive;

    return WirraCard(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: isCurrent
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(WirraSurface.radius - 4),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(meta.label,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: WirraColors.navy)),
                ),
                if (isCurrent) const WirraTagChip(label: 'Current plan'),
                if (!isCurrent && showPromo)
                  WirraTagChip(label: '${promoLabel ?? 'Launch offer'} — ${price.percentOff}% OFF'),
              ],
            ),
            const SizedBox(height: 4),
            Text(meta.blurb, style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.6))),
            const SizedBox(height: 10),
            if (price != null && price.originalPrice > 0)
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (showPromo) ...[
                    Text(
                      'KSh ${price.originalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: WirraColors.navyAlpha(0.4),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text('KSh ${price.effectivePrice.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WirraColors.orange)),
                  Text('/mo', style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.5))),
                ],
              )
            else
              const Text('Free', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: WirraColors.navy)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check_circle, size: 14, color: Color(0xFF15803D)),
                const SizedBox(width: 6),
                Text(
                  '${meta.credits == -1 ? 'Unlimited' : meta.credits} confirmed requests',
                  style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.7)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            WirraButton(
              label: isCurrent ? 'Current plan' : (busy ? 'Switching…' : 'Switch to this plan'),
              expand: true,
              onPressed: isCurrent || anyBusy ? null : onSwitch,
            ),
          ],
        ),
      ),
    );
  }
}

/// M-Pesa top-up dialog used when a plan change comes back 402. Reuses
/// WalletRepository.instance's initiateTopUp/pollUntilDone exactly as
/// WalletScreen does, pre-filled with the shortfall between the plan's
/// price and the current wallet balance.
class _TopUpDialog extends StatefulWidget {
  final PlanChangeFundingRequired shortfall;
  const _TopUpDialog({required this.shortfall});

  @override
  State<_TopUpDialog> createState() => _TopUpDialogState();
}

class _TopUpDialogState extends State<_TopUpDialog> {
  late final TextEditingController _amountController =
      TextEditingController(text: widget.shortfall.shortfall.toStringAsFixed(0));
  final _phoneController = TextEditingController();

  bool _funding = false;
  String? _status;
  String? _error;

  Future<void> _fund() async {
    final amount = num.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      setState(() => _error = 'Enter the M-Pesa number that should receive the payment prompt.');
      return;
    }
    setState(() {
      _funding = true;
      _error = null;
      _status = 'Sending STK push to your phone…';
    });
    try {
      final checkoutRequestId = await WalletRepository.instance.initiateTopUp(
        amount: amount,
        phone: _phoneController.text.trim(),
      );
      setState(() => _status = 'Enter your M-Pesa PIN on ${_phoneController.text.trim()} to complete the payment.');
      await WalletRepository.instance.pollUntilDone(checkoutRequestId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DioException catch (e) {
      setState(() {
        _error = ApiException.fromDioError(e).message;
        _status = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _status = null;
      });
    } finally {
      if (mounted) setState(() => _funding = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Top up to continue'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your WIRRA Coins balance is short by KSh ${widget.shortfall.shortfall.toStringAsFixed(0)} for this '
            'plan. Top up via M-Pesa and we\'ll switch your plan automatically once it lands.',
            style: TextStyle(fontSize: 13, color: WirraColors.navyAlpha(0.7)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Amount (KSh)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _funding ? null : _fund(),
            decoration: const InputDecoration(labelText: 'M-Pesa phone number', hintText: '07xx xxx xxx'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!, style: const TextStyle(color: Colors.green)),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _funding ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _funding ? null : _fund,
          child: _funding
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Top up & continue'),
        ),
      ],
    );
  }
}
