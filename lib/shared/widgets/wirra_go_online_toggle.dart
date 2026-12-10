import 'package:flutter/material.dart';
import '../../features/requests/requests_repository.dart';

/// Quick online/offline switch for professionals, shown in the dashboard
/// shell's header so it's always one tap away — matching the website's
/// GoOnlineToggle, which lives next to the notification bell on every page.
class WirraGoOnlineToggle extends StatefulWidget {
  const WirraGoOnlineToggle({super.key});

  @override
  State<WirraGoOnlineToggle> createState() => _WirraGoOnlineToggleState();
}

class _WirraGoOnlineToggleState extends State<WirraGoOnlineToggle> {
  bool? _isOnline;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final isOnline = await RequestsRepository.instance.isOnline();
      if (mounted) setState(() => _isOnline = isOnline);
    } catch (_) {
      if (mounted) setState(() => _isOnline = false);
    }
  }

  Future<void> _toggle() async {
    if (_isOnline == null || _busy) return;
    final next = !_isOnline!;
    setState(() {
      _busy = true;
      _isOnline = next;
    });
    try {
      final confirmed = await RequestsRepository.instance.setOnline(next);
      if (mounted) setState(() => _isOnline = confirmed);
    } catch (_) {
      if (mounted) setState(() => _isOnline = !next);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isOnline == null) return const SizedBox(width: 16, height: 16);
    final online = _isOnline!;
    return Tooltip(
      message: online ? "You're online — tap to go offline" : 'Tap to start receiving nearby requests',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: _busy ? null : _toggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: online ? Colors.green : Colors.transparent,
            border: Border.all(color: online ? Colors.green : Colors.green.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: online ? Colors.white : Colors.green),
              const SizedBox(width: 6),
              Text(
                online ? 'Online' : 'Go Online',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: online ? Colors.white : Colors.green.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
