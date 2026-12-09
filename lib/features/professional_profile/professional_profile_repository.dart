import '../../core/api_client.dart';
import 'models.dart';

/// Reads a single professional's public profile — see docs/api-contract.md.
/// Public, read-only, no auth required (same endpoint the website's public
/// profile page would use).
class ProfessionalProfileRepository {
  ProfessionalProfileRepository._();
  static final instance = ProfessionalProfileRepository._();

  Future<ProfessionalProfileDetail> getProfile(String professionalId) async {
    final res = await ApiClient.instance.dio.get('/api/professionals/$professionalId');
    return ProfessionalProfileDetail.fromJson(res.data['profile'] as Map<String, dynamic>);
  }
}
