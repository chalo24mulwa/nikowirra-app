import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/api_exception.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import 'agency_repository.dart';
import 'models.dart';

/// Self-contained company-details form: companyName/registrationNumber/
/// industry via GET/PUT /api/company-profile. Reusable wherever a
/// COMPANY-kind account (agency or business customer) needs to edit its
/// profile — it loads, edits and saves on its own.
class CompanyProfileForm extends StatefulWidget {
  /// Called after a successful save, with the saved profile.
  final ValueChanged<CompanyProfile>? onSaved;

  const CompanyProfileForm({super.key, this.onSaved});

  @override
  State<CompanyProfileForm> createState() => _CompanyProfileFormState();
}

class _CompanyProfileFormState extends State<CompanyProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _companyName = TextEditingController();
  final _registrationNumber = TextEditingController();
  final _industry = TextEditingController();

  bool _loading = true;
  bool _loadError = false;
  bool _saving = false;
  bool _verified = false;
  String? _error;
  String? _savedMessage;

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
      final profile = await AgencyRepository.instance.companyProfile();
      if (!mounted) return;
      setState(() {
        if (profile != null) {
          _companyName.text = profile.companyName;
          _registrationNumber.text = profile.registrationNumber ?? '';
          _industry.text = profile.industry ?? '';
          _verified = profile.verified;
        }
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _savedMessage = null;
    });
    try {
      final profile = await AgencyRepository.instance.updateCompanyProfile(
        companyName: _companyName.text.trim(),
        registrationNumber: _registrationNumber.text.trim(),
        industry: _industry.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _verified = profile.verified;
        _savedMessage = 'Saved.';
      });
      widget.onSaved?.call(profile);
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioError(e).message);
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _companyName.dispose();
    _registrationNumber.dispose();
    _industry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError) return LoadErrorView(onRetry: _load);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WirraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Company details', style: TextStyle(fontWeight: FontWeight.w700))),
                      if (_verified)
                        Text('Verified', style: TextStyle(color: WirraColors.orange, fontWeight: FontWeight.w600, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyName,
                    decoration: const InputDecoration(labelText: 'Company name'),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid company name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _registrationNumber,
                    decoration: const InputDecoration(labelText: 'Registration number (optional)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _industry,
                    decoration: const InputDecoration(labelText: 'Industry (optional)'),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            if (_savedMessage != null) ...[
              const SizedBox(height: 16),
              Text(_savedMessage!, style: const TextStyle(color: Colors.green)),
            ],
            const SizedBox(height: 24),
            WirraButton(
              label: _saving ? 'Saving…' : 'Save company details',
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
