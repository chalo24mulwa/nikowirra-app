import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import 'affiliate_repository.dart';

/// Shown instead of the overview when GET /api/affiliates/me says the
/// logged-in Customer/Professional hasn't applied to the affiliate program
/// yet. Submits POST /api/affiliates/apply-existing — only the payout phone
/// is required; businessName is backfilled server-side.
class AffiliateApplyForm extends StatefulWidget {
  final VoidCallback onApplied;
  const AffiliateApplyForm({super.key, required this.onApplied});

  @override
  State<AffiliateApplyForm> createState() => _AffiliateApplyFormState();
}

class _AffiliateApplyFormState extends State<AffiliateApplyForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _submitting = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await AffiliateRepository.instance.applyExisting(payoutPhone: _phoneController.text.trim());
      if (!mounted) return;
      setState(() => _submitted = true);
      widget.onApplied();
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioError(e).message);
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 40),
          Icon(LucideIcons.badgeCheck, size: 48, color: WirraColors.orange),
          const SizedBox(height: 16),
          Text(
            'Application submitted',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            "Your application to join the WIRRA Affiliate Program is under review. We'll let you know as soon as it's approved.",
            textAlign: TextAlign.center,
            style: TextStyle(color: WirraColors.navyAlpha(0.6)),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Icon(LucideIcons.megaphone, size: 40, color: WirraColors.orange),
        const SizedBox(height: 12),
        Text('Become a WIRRA affiliate', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Earn commission for every member you refer who goes on to hire or get hired through WIRRA.',
          style: TextStyle(color: WirraColors.navyAlpha(0.6)),
        ),
        const SizedBox(height: 20),
        WirraCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'M-Pesa payout number',
                    hintText: '07xx xxx xxx',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 7) ? 'Enter a valid Kenyan M-Pesa number' : null,
                  onFieldSubmitted: (_) => _submitting ? null : _submit(),
                ),
                const SizedBox(height: 6),
                Text(
                  "This is where your commission payouts will be sent once they're approved.",
                  style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 16),
                _submitting
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                      )
                    : WirraButton(label: 'Apply now', onPressed: _submit, expand: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
