import 'dart:async';

import 'package:flutter/material.dart';
import '../../shared/widgets/dashboard_scaffold.dart';
import '../auth/session_user.dart';
import '../messaging/messages_screen.dart';
import '../requests/create_request_screen.dart';
import '../requests/models.dart';
import '../requests/my_requests_screen.dart';
import '../requests/requests_repository.dart';
import '../wallet/wallet_screen.dart';

/// Polls for newly-arrived quotations every 5s, matching the website's own
/// QuotationPopupAlert component, and shows the same accept/decline popup.
class CustomerDashboardScreen extends StatefulWidget {
  final SessionUser user;
  const CustomerDashboardScreen({super.key, required this.user});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  final _myRequestsKey = GlobalKey<MyRequestsScreenState>();
  Timer? _popupPoller;
  bool _showingPopup = false;

  @override
  void initState() {
    super.initState();
    _popupPoller = Timer.periodic(const Duration(seconds: 5), (_) => _checkPopups());
  }

  @override
  void dispose() {
    _popupPoller?.cancel();
    super.dispose();
  }

  Future<void> _checkPopups() async {
    if (_showingPopup || !mounted) return;
    try {
      final popups = await RequestsRepository.instance.pendingPopups();
      for (final q in popups) {
        if (!mounted) return;
        await _showPopup(q);
      }
    } catch (_) {
      // Silent — this is a background nice-to-have, not a critical path.
    }
  }

  Future<void> _showPopup(Quotation q) async {
    _showingPopup = true;
    final accept = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('New quotation received'),
        content: Text('${q.professionalName ?? 'A professional'} quoted ${q.priceLabel}.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Decline')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Accept')),
        ],
      ),
    );
    _showingPopup = false;
    if (accept == null) return;
    try {
      if (accept) {
        await RequestsRepository.instance.acceptQuotation(q.id);
      } else {
        await RequestsRepository.instance.declineQuotation(q.id);
      }
      _myRequestsKey.currentState?.refresh();
    } catch (_) {}
  }

  Future<void> _createRequest() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CreateRequestScreen()),
    );
    if (created == true) {
      _myRequestsKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DashboardScaffold(
      title: 'Hi, ${widget.user.name.split(' ').first}',
      tabCount: 3,
      bottom: const TabBar(
        tabs: [
          Tab(text: 'My Requests'),
          Tab(text: 'Messages'),
          Tab(text: 'Wallet'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createRequest,
        tooltip: 'New service request',
        child: const Icon(Icons.add),
      ),
      body: TabBarView(
        children: [
          MyRequestsScreen(key: _myRequestsKey),
          const MessagesScreen(),
          const WalletScreen(),
        ],
      ),
    );
  }
}
