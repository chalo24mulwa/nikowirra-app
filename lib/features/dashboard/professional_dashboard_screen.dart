import 'package:flutter/material.dart';
import '../../shared/widgets/dashboard_scaffold.dart';
import '../auth/session_user.dart';
import '../hiring/hiring_invitations_screen.dart';
import '../messaging/messages_screen.dart';
import '../requests/nearby_requests_screen.dart';
import '../requests/requests_repository.dart';
import '../wallet/wallet_screen.dart';

class ProfessionalDashboardScreen extends StatefulWidget {
  final SessionUser user;
  const ProfessionalDashboardScreen({super.key, required this.user});

  @override
  State<ProfessionalDashboardScreen> createState() => _ProfessionalDashboardScreenState();
}

class _ProfessionalDashboardScreenState extends State<ProfessionalDashboardScreen> {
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
    return DashboardScaffold(
      title: 'Hi, ${widget.user.name.split(' ').first}',
      tabCount: 4,
      actions: [
        Row(
          children: [
            Text(_isOnline == true ? 'Online' : 'Offline', style: const TextStyle(fontSize: 13)),
            Switch(
              value: _isOnline ?? false,
              onChanged: _isOnline == null ? null : _toggleOnline,
            ),
          ],
        ),
      ],
      bottom: const TabBar(
        tabs: [
          Tab(text: 'Nearby'),
          Tab(text: 'Invitations'),
          Tab(text: 'Messages'),
          Tab(text: 'Wallet'),
        ],
      ),
      body: const TabBarView(
        children: [
          NearbyRequestsScreen(),
          HiringInvitationsScreen(),
          MessagesScreen(),
          WalletScreen(),
        ],
      ),
    );
  }
}
