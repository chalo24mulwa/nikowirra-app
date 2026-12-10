import 'package:flutter/material.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import 'company_profile_form.dart';

/// Agency's own company profile — thin wrapper around the reusable
/// [CompanyProfileForm] (also usable by business-customer accounts).
class AgencyProfileScreen extends StatelessWidget {
  const AgencyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WirraAppBar(title: 'Agency profile'),
      body: const CompanyProfileForm(),
    );
  }
}
