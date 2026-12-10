import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// src/app/api/saved-professionals/route.ts (list) and
/// src/app/api/saved-professionals/[id]/route.ts (save/unsave by
/// professionalId) on the website for the exact request/response shapes.
/// Customer-only; the server rejects these for any other role.
class SavedProfessionalsRepository {
  SavedProfessionalsRepository._();
  static final instance = SavedProfessionalsRepository._();

  Future<List<SavedProfessional>> list() async {
    final res = await ApiClient.instance.dio.get('/api/saved-professionals');
    return (res.data['saved'] as List<dynamic>)
        .map((s) => SavedProfessional.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(String professionalId) async {
    await ApiClient.instance.dio.post('/api/saved-professionals/$professionalId');
  }

  Future<void> unsave(String professionalId) async {
    await ApiClient.instance.dio.delete('/api/saved-professionals/$professionalId');
  }
}
