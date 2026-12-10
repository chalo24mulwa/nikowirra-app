import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/api_exception.dart';
import '../../shared/widgets/load_error_view.dart';
import 'models.dart';
import 'requests_repository.dart';

class NearbyRequestsScreen extends StatefulWidget {
  const NearbyRequestsScreen({super.key});

  @override
  State<NearbyRequestsScreen> createState() => NearbyRequestsScreenState();
}

class NearbyRequestsScreenState extends State<NearbyRequestsScreen> {
  List<ServiceRequest> _requests = [];
  bool _loading = true;
  bool _loadError = false;
  Position? _myPosition;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> _tryLocatePosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return;
      }
      if (!await Geolocator.isLocationServiceEnabled()) return;
      _myPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
      );
    } catch (_) {
      // Distance badges are a nice-to-have — never block the list on this.
    }
  }

  double? _distanceTo(ServiceRequest r) {
    if (r.distanceKm != null) return r.distanceKm;
    if (_myPosition == null || r.latitude == null || r.longitude == null) return null;
    return Geolocator.distanceBetween(_myPosition!.latitude, _myPosition!.longitude, r.latitude!, r.longitude!) / 1000;
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    await _tryLocatePosition();
    try {
      final requests = await RequestsRepository.instance.nearbyRequests();
      requests.sort((a, b) {
        final da = _distanceTo(a) ?? double.infinity;
        final db = _distanceTo(b) ?? double.infinity;
        return da.compareTo(db);
      });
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

  Future<void> _decline(ServiceRequest r) async {
    try {
      await RequestsRepository.instance.declineNearbyRequest(r.id);
      await refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    }
  }

  Future<void> _quote(ServiceRequest r) async {
    final result = await showDialog<_QuoteResult>(context: context, builder: (_) => _QuoteDialog());
    if (result == null) return;
    try {
      await RequestsRepository.instance.submitQuotation(
        requestId: r.id,
        amount: result.amount,
        pricingMethod: result.pricingMethod,
        message: result.message,
      );
      await refresh();
    } on DioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiException.fromDioError(e).message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: refresh);
    if (_requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(children: const [SizedBox(height: 120), Center(child: Text('No nearby requests right now.'))]),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          final r = _requests[index];
          final distance = _distanceTo(r);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(r.categoryName ?? 'Service request', style: const TextStyle(fontWeight: FontWeight.bold))),
                      if (distance != null) Chip(label: Text('${distance.toStringAsFixed(1)} km')),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${r.county}${r.town != null ? ', ${r.town}' : ''}'),
                  const SizedBox(height: 8),
                  Text(r.description),
                  if (r.budgetAmount != null) ...[
                    const SizedBox(height: 8),
                    Text('Budget: KSh ${r.budgetAmount!.toStringAsFixed(0)}${r.budgetMethod == 'PER_HOUR' ? '/hr' : ''}'),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(onPressed: () => _decline(r), child: const Text('Not interested'))),
                      const SizedBox(width: 12),
                      Expanded(child: ElevatedButton(onPressed: () => _quote(r), child: const Text('Send quote'))),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuoteResult {
  final double? amount;
  final String pricingMethod;
  final String? message;
  _QuoteResult({required this.amount, required this.pricingMethod, this.message});
}

class _QuoteDialog extends StatefulWidget {
  @override
  State<_QuoteDialog> createState() => _QuoteDialogState();
}

class _QuoteDialogState extends State<_QuoteDialog> {
  final _amount = TextEditingController();
  final _message = TextEditingController();
  String _method = 'PER_JOB';
  bool get _isOpen => _method == 'OPEN';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send a quote'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (!_isOpen)
                Expanded(
                  child: TextField(
                    controller: _amount,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount (KSh)'),
                  ),
                ),
              if (!_isOpen) const SizedBox(width: 12),
              DropdownButton<String>(
                value: _method,
                items: const [
                  DropdownMenuItem(value: 'PER_JOB', child: Text('Per job')),
                  DropdownMenuItem(value: 'PER_HOUR', child: Text('Per hour')),
                  DropdownMenuItem(value: 'OPEN', child: Text('Open (negotiate later)')),
                ],
                onChanged: (v) => setState(() => _method = v ?? _method),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(controller: _message, maxLines: 2, decoration: const InputDecoration(labelText: 'Message (optional)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            double? amount;
            if (!_isOpen) {
              amount = double.tryParse(_amount.text.trim());
              if (amount == null || amount <= 0) return;
            }
            Navigator.of(context).pop(_QuoteResult(amount: amount, pricingMethod: _method, message: _message.text.trim()));
          },
          child: const Text('Send'),
        ),
      ],
    );
  }
}
