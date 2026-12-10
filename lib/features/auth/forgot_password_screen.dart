import 'package:flutter/material.dart';
import '../../shared/widgets/branded_scaffold.dart';
import '../../shared/widgets/wirra_password_field.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_email.text.contains('@')) {
      setState(() => _error = 'Enter a valid email.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthRepository.instance.forgotPassword(email: _email.text.trim());
      setState(() {
        _codeSent = true;
        _info = "If that email has an account, we've sent a reset code to it.";
      });
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_code.text.trim().length != 6 || _newPassword.text.length < 6) {
      setState(() => _error = 'Enter the 6-digit code and a password of at least 6 characters.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthRepository.instance.resetPassword(
        email: _email.text.trim(),
        code: _code.text.trim(),
        password: _newPassword.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset. Please log in with your new password.')),
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      title: 'Reset your password',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            enabled: !_codeSent,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: _codeSent ? null : (_) => _loading ? null : _sendCode(),
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          if (_codeSent) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Reset code'),
            ),
            WirraPasswordField(
              controller: _newPassword,
              labelText: 'New password',
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _loading ? null : _resetPassword(),
            ),
          ],
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          if (_info != null) Text(_info!, style: const TextStyle(color: Colors.green)),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _loading ? null : (_codeSent ? _resetPassword : _sendCode),
            child: _loading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_codeSent ? 'Reset password' : 'Send reset code'),
          ),
        ],
      ),
    );
  }
}
