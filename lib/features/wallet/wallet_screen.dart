import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import 'models.dart';
import 'wallet_repository.dart';

const _quickAmounts = [100, 150, 500, 1000, 2000];

const _typeLabels = {
  'FUNDING': 'Wallet top-up',
  'HIRING_FEE': 'Hiring request fee',
  'CONTACT_UNLOCK': 'Contact unlock',
  'SUBSCRIPTION': 'Subscription',
  'REFUND': 'Refund',
  'ADJUSTMENT': 'Adjustment',
};

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _amountController = TextEditingController(text: '500');
  final _phoneController = TextEditingController();

  WalletSummary? _summary;
  bool _loading = true;
  bool _loadError = false;
  bool _funding = false;
  String? _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loadError = false);
    try {
      final summary = await WalletRepository.instance.summary();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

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
      setState(() => _status = 'KSh ${amount.toStringAsFixed(0)} added to your wallet.');
      await _refresh();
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
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _refresh);

    final balance = _summary?.balance ?? 0;
    final totalSpent = _summary?.totalSpent ?? 0;
    final transactions = _summary?.transactions ?? const <WalletTransaction>[];

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Available WIRRA Coins', value: 'KSh $balance')),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Total spent', value: 'KSh $totalSpent')),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Fund your wallet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    'Sends a real M-Pesa STK push to your phone — your wallet is only credited once Safaricom confirms the payment.',
                    style: TextStyle(color: Colors.black.withValues(alpha: 0.6), fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final v in _quickAmounts)
                        ChoiceChip(
                          label: Text('KSh $v'),
                          selected: _amountController.text == v.toString(),
                          onSelected: (_) => setState(() => _amountController.text = v.toString()),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _funding ? null : _fund,
                    child: _funding
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Fund via M-Pesa'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Transaction history', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No transactions yet.'),
            )
          else
            ...transactions.map(
              (t) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  t.type == 'FUNDING' ? Icons.arrow_upward : Icons.arrow_downward,
                  color: t.type == 'FUNDING' ? Colors.green : WirraColors.orange,
                ),
                title: Text(_typeLabels[t.type] ?? t.type),
                subtitle: Text(t.createdAt.toLocal().toString()),
                trailing: Text(
                  '${t.type == 'FUNDING' ? '+' : '-'}KSh ${t.amount}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: t.type == 'FUNDING' ? Colors.green : WirraColors.navy,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.black.withValues(alpha: 0.6), fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
