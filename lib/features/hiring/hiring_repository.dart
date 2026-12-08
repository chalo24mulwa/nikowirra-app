import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// docs/api-contract.md for the exact request/response shapes.
class HiringRepository {
  HiringRepository._();
  static final instance = HiringRepository._();

  Future<List<HiringInvitation>> invitations() async {
    final res = await ApiClient.instance.dio.get('/api/hiring-requests/invitations');
    return (res.data['invitations'] as List<dynamic>)
        .map((i) => HiringInvitation.fromJson(i as Map<String, dynamic>))
        .toList();
  }

  Future<void> respond(String recipientId, {required bool accept}) async {
    await ApiClient.instance.dio.post(
      '/api/hiring-requests/recipients/$recipientId/respond',
      data: {'action': accept ? 'ACCEPT' : 'DECLINE'},
    );
  }
}
