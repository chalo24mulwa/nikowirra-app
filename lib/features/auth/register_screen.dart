import 'package:flutter/material.dart';
import '../../shared/widgets/branded_scaffold.dart';
import '../../shared/widgets/wirra_password_field.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';
import 'continue_with_google_button.dart';
import 'verify_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String initialRole;
  const RegisterScreen({super.key, this.initialRole = 'CUSTOMER'});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _companyName = TextEditingController();
  late String _role = widget.initialRole;
  String _accountKind = 'INDIVIDUAL';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _companyName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final userId = await AuthRepository.instance.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
        role: _role,
        accountKind: _accountKind,
        companyName: _accountKind == 'COMPANY' ? _companyName.text.trim() : null,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => VerifyScreen(userId: userId)));
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      title: 'Create your account',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'CUSTOMER', label: Text('Customer')),
                ButtonSegment(value: 'PROFESSIONAL', label: Text('Professional')),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'INDIVIDUAL', label: Text('Individual')),
                ButtonSegment(value: 'COMPANY', label: Text('Company')),
              ],
              selected: {_accountKind},
              onSelectionChanged: (s) => setState(() => _accountKind = s.first),
            ),
            if (_accountKind == 'COMPANY') ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyName,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Company name'),
                validator: (v) =>
                    (_accountKind == 'COMPANY' && (v == null || v.trim().length < 2)) ? 'Enter a valid company name' : null,
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Name is too short' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Phone (07xx xxx xxx)'),
              validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 16),
            WirraPasswordField(
              controller: _password,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _loading ? null : _submit(),
              validator: (v) => (v == null || v.length < 6) ? 'At least 6 characters' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Register'),
            ),
            const SizedBox(height: 16),
            ContinueWithGoogleButton(role: _role),
          ],
        ),
      ),
    );
  }
}
