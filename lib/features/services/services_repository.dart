import '../../core/api_client.dart';
import 'models.dart';

/// Reads the services directory taxonomy from the shared WIRRA backend —
/// see docs/api-contract.md. The endpoint is read-only and public (no auth
/// required), just like the website's /services pages.
class ServicesRepository {
  ServicesRepository._();
  static final instance = ServicesRepository._();

  Future<List<TaxonomyMainCategory>> getTaxonomyTree() async {
    final res = await ApiClient.instance.dio.get('/api/categories/tree');
    return (res.data['mainCategories'] as List<dynamic>)
        .map((c) => TaxonomyMainCategory.fromJson(c as Map<String, dynamic>))
        .toList();
  }
}
