import '../../core/api_client.dart';
import 'models.dart';

/// Paginated, filterable professional search — see docs/api-contract.md.
/// Backs both the "Find Professionals" screen and the locations browser
/// (which filters by countyId/townId instead of showing its own filter UI).
class SearchRepository {
  SearchRepository._();
  static final instance = SearchRepository._();

  Future<ProfessionalSearchPage> searchProfessionals(
    ProfessionalSearchFilters filters, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final res = await ApiClient.instance.dio.get(
      '/api/professionals/search',
      queryParameters: filters.toQuery(page: page, pageSize: pageSize),
    );
    return ProfessionalSearchPage.fromJson(res.data as Map<String, dynamic>);
  }
}
