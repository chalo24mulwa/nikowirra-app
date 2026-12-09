import '../../core/api_client.dart';
import 'models.dart';

/// Reads the locations directory (County -> Town) from the shared WIRRA
/// backend — see docs/api-contract.md. Public, read-only, no auth required.
class LocationsRepository {
  LocationsRepository._();
  static final instance = LocationsRepository._();

  Future<List<LocationCounty>> getLocationTree() async {
    final res = await ApiClient.instance.dio.get('/api/locations/tree');
    return (res.data['counties'] as List<dynamic>)
        .map((c) => LocationCounty.fromJson(c as Map<String, dynamic>))
        .toList();
  }
}
