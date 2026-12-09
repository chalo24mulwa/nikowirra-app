import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../../shared/widgets/wirra_status_pill.dart';
import 'models.dart';
import 'settings_repository.dart';

/// Account security settings — mirrors AccountSecurityPanel.tsx: one email
/// and one phone per account, each changeable only by confirming a code
/// sent to the new value.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AccountDetails? _account;
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      final account = await SettingsRepository.instance.account();
      if (!mounted) return;
      setState(() {
        _account = account;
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

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError || _account == null) return LoadErrorView(onRetry: _load);
    final account = _account!;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Account security',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: WirraColors.navy)),
          const SizedBox(height: 4),
          Text(
            'One email and one phone number per WIRRA account. Changing either requires confirming a code sent to the new value.',
            style: TextStyle(fontSize: 12, color: WirraColors.navyAlpha(0.5)),
          ),
          const SizedBox(height: 16),
          WirraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ContactRow(
                  icon: LucideIcons.mail,
                  value: account.email,
                  verified: account.emailVerified,
                  kind: _ContactKind.email,
                  pending: account.pendingEmail,
                  onChanged: _load,
                ),
                const Divider(height: 28),
                _ContactRow(
                  icon: LucideIcons.phone,
                  value: account.phone ?? 'Not set',
                  verified: account.phoneVerified,
                  kind: _ContactKind.phone,
                  pending: account.pendingPhone,
                  onChanged: _load,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _ContactKind { email, phone }

class _ContactRow extends StatefulWidget {
  final IconData icon;
  final String value;
  final bool verified;
  final _ContactKind kind;
  final String? pending;
  final VoidCallback onChanged;

  const _ContactRow({
    required this.icon,
    required this.value,
    required this.verified,
    required this.kind,
    required this.pending,
    required this.onChanged,
  });

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  bool _editing = false;
  bool _awaitingCode = false;
  bool _busy = false;
  String? _error;
  String? _message;
  String? _devCode;
  final _value = TextEditingController();
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _awaitingCode = widget.pending != null;
  }

  @override
  void dispose() {
    _value.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _kindLabel => widget.kind == _ContactKind.email ? 'email' : 'phone';
  String get _purpose => widget.kind == _ContactKind.email ? 'EMAIL_CHANGE' : 'PHONE_CHANGE';

  Future<void> _requestChange() async {
    if (_value.text.trim().isEmpty) {
      setState(() => _error = 'Enter a new $_kindLabel.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      final devCode = await SettingsRepository.instance.requestContactChange(
        email: widget.kind == _ContactKind.email ? _value.text.trim() : null,
        phone: widget.kind == _ContactKind.phone ? _value.text.trim() : null,
      );
      if (!mounted) return;
      setState(() {
        _awaitingCode = true;
        _devCode = devCode;
        _message = 'A verification code was sent to your new $_kindLabel.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = ApiException.fromDioError(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmChange() async {
    if (_code.text.trim().isEmpty) {
      setState(() => _error = 'Enter the verification code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SettingsRepository.instance.confirmContactChange(purpose: _purpose, code: _code.text.trim());
      if (!mounted) return;
      setState(() {
        _editing = false;
        _awaitingCode = false;
        _value.clear();
        _code.clear();
        _devCode = null;
      });
      widget.onChanged();
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = ApiException.fromDioError(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(widget.icon, size: 16, color: WirraColors.navyAlpha(0.4)),
            const SizedBox(width: 8),
            Expanded(child: Text(widget.value, style: const TextStyle(fontSize: 14, color: WirraColors.navy))),
            if (widget.verified) const WirraVerifiedBadge(),
          ],
        ),
        if (!_editing && widget.pending == null)
          TextButton(
            onPressed: () => setState(() => _editing = true),
            child: Text('Change $_kindLabel', style: TextStyle(fontSize: 12, color: WirraColors.orange)),
          ),
        if (_editing || widget.pending != null) ...[
          const SizedBox(height: 8),
          if (widget.pending != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Pending change to ${widget.pending} — enter the code sent to confirm.',
                  style: const TextStyle(fontSize: 12, color: Colors.amber)),
            ),
          if (!_awaitingCode) ...[
            TextField(
              controller: _value,
              decoration: InputDecoration(hintText: widget.kind == _ContactKind.email ? 'new@example.com' : '07xx xxx xxx'),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: WirraButton(label: _busy ? 'Sending…' : 'Send code', onPressed: _busy ? null : _requestChange)),
              const SizedBox(width: 8),
              WirraButton(
                label: 'Cancel',
                variant: WirraButtonVariant.ghost,
                onPressed: () => setState(() => _editing = false),
              ),
            ]),
          ] else ...[
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '123456'),
            ),
            const SizedBox(height: 8),
            WirraButton(label: _busy ? 'Confirming…' : 'Confirm', onPressed: _busy ? null : _confirmChange, expand: true),
          ],
          if (_devCode != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Development mode — your code is $_devCode.',
                  style: const TextStyle(fontSize: 12, color: Colors.amber)),
            ),
          if (_message != null)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!, style: const TextStyle(fontSize: 12, color: Colors.green))),
          if (_error != null)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.red))),
        ],
      ],
    );
  }
}
