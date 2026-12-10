import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/api_exception.dart';
import '../../../core/theme.dart';
import '../../wallet/wallet_repository.dart';

/// M-Pesa top-up dialog shown when a hiring request's fee exceeds the
/// customer's WIRRA Coins balance. Mirrors
/// lib/features/subscription/subscription_screen.dart's private
/// `_TopUpDialog` (itself mirroring the website's FundingPrompt.tsx) for
/// the same top-up-then-retry UX, so it's pulled out here as a shared
/// widget for both HireWorkersScreen (right after creating a hiring
/// request) and MyHiringRequestsScreen (resuming one later).
///
/// Pops `true` once the top-up completes, `false`/`null` if the user
/// cancels. The caller is responsible for retrying the hiring-request call
/// (create/resume) afterwards.
class HiringFeeTopUpDialog extends StatefulWidget {
  final num requiredAmount;
  final num walletBalance;

  const HiringFeeTopUpDialog({super.key, required this.requiredAmount, required this.walletBalance});

  @override
  State<HiringFeeTopUpDialog> createState() => _HiringFeeTopUpDialogState();
}

class _HiringFeeTopUpDialogState extends State<HiringFeeTopUpDialog> {
  late final num _shortfall =
      (widget.requiredAmount - widget.walletBalance) > 0 ? widget.requiredAmount - widget.walletBalance : widget.requiredAmount;
  late final TextEditingController _amountController = TextEditingController(text: _shortfall.toStringAsFixed(0));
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
      title: const Text('Top up to send this hiring request'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your WIRRA Coins balance is short by KSh ${_shortfall.toStringAsFixed(0)} for this hiring '
            'request\'s KSh ${widget.requiredAmount.toStringAsFixed(0)} fee. Top up via M-Pesa and we\'ll '
            'send it automatically once it lands.',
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
