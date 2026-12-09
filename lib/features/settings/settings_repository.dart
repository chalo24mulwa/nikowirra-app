import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly, mirroring
/// AccountSecurityPanel.tsx on the website.
class SettingsRepository {
  SettingsRepository._();
  static final instance = SettingsRepository._();

  Future<AccountDetails> account() async {
    final res = await ApiClient.instance.dio.get('/api/account');
    return AccountDetails.fromJson(res.data['account'] as Map<String, dynamic>);
  }

  /// Sends a verification code to the new email/phone. Returns the
  /// dev-mode code when no email/SMS provider is configured (null in
  /// production), matching the website's devEmailCode/devPhoneCode fields.
  Future<String?> requestContactChange({String? email, String? phone}) async {
    final res = await ApiClient.instance.dio.post('/api/account/contact/request-change', data: {
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    });
    return (email != null ? res.data['emailDevCode'] : res.data['phoneDevCode']) as String?;
  }

  Future<void> confirmContactChange({required String purpose, required String code}) async {
    await ApiClient.instance.dio.post('/api/account/contact/confirm-change', data: {
      'purpose': purpose,
      'code': code,
    });
  }
}
