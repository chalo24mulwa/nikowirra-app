import '../../core/api_client.dart';

/// Registers/unregisters this device's FCM token with the shared WIRRA
/// backend — see docs/api-contract.md.
class PushRepository {
  PushRepository._();
  static final instance = PushRepository._();

  Future<void> registerToken(String token, String platform) async {
    await ApiClient.instance.dio.post('/api/notifications/device-token', data: {
      'token': token,
      'platform': platform,
    });
  }

  Future<void> unregisterToken(String token) async {
    await ApiClient.instance.dio.delete('/api/notifications/device-token', data: {'token': token});
  }
}
