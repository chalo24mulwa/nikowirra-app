import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../requests/nearby_requests_screen.dart';
import '../requests/requests_repository.dart';

/// Wraps NearbyRequestsScreen with the online/offline toggle that used to
/// live in professional_dashboard_screen.dart's app bar — kept alongside
/// the screen itself now that the app bar is shared across all nav items.
class ProfessionalNearbyTab extends StatefulWidget {
  const ProfessionalNearbyTab({super.key});

  @override
  State<ProfessionalNearbyTab> createState() => _ProfessionalNearbyTabState();
}

class _ProfessionalNearbyTabState extends State<ProfessionalNearbyTab> {
  bool? _isOnline;

  @override
  void initState() {
    super.initState();
    _loadOnlineStatus();
  }

  Future<void> _loadOnlineStatus() async {
    try {
      final isOnline = await RequestsRepository.instance.isOnline();
      if (mounted) setState(() => _isOnline = isOnline);
    } catch (_) {
      if (mounted) setState(() => _isOnline = false);
    }
  }

  Future<void> _toggleOnline(bool value) async {
    setState(() => _isOnline = value);
    try {
      final confirmed = await RequestsRepository.instance.setOnline(value);
      if (mounted) setState(() => _isOnline = confirmed);
    } catch (_) {
      if (mounted) setState(() => _isOnline = !value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Text(_isOnline == true ? 'You are online' : 'You are offline',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: WirraColors.navy)),
              const Spacer(),
              Switch(value: _isOnline ?? false, onChanged: _isOnline == null ? null : _toggleOnline),
            ],
          ),
        ),
        const Expanded(child: NearbyRequestsScreen()),
      ],
    );
  }
}
