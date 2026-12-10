import 'package:flutter/material.dart';
import '../../shared/widgets/branded_scaffold.dart';
import '../dashboard/role_router.dart';
import 'auth_controller.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';

class VerifyScreen extends StatefulWidget {
  final String userId;
  const VerifyScreen({super.key, required this.userId});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_code.text.trim().length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await AuthRepository.instance.verify(userId: widget.userId, emailCode: _code.text.trim());
      if (!mounted) return;
      AuthController.instance.setAuthenticated(user);
      goToDashboard(context);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      await AuthRepository.instance.resendCode(userId: widget.userId, purpose: 'EMAIL_VERIFY');
      setState(() => _info = 'A new code has been sent to your email.');
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      title: 'Verify your account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "We've sent a 6-digit code to your email. Enter it below to activate your account.",
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _loading ? null : _submit(),
            decoration: const InputDecoration(labelText: 'Verification code'),
          ),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          if (_info != null) Text(_info!, style: const TextStyle(color: Colors.green)),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Verify'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _resending ? null : _resend,
            child: Text(_resending ? 'Sending…' : 'Resend code'),
          ),
        ],
      ),
    );
  }
}
