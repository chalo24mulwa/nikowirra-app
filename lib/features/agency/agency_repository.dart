import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// src/app/api/agency/workers, src/app/api/categories/tree,
/// src/app/api/locations/tree and src/app/api/company-profile on the
/// website for the exact request/response shapes.
class AgencyRepository {
  AgencyRepository._();
  static final instance = AgencyRepository._();

  Dio get _dio => ApiClient.instance.dio;

  // --- Workers roster ---

  Future<List<AgencyWorker>> workers() async {
    final res = await _dio.get('/api/agency/workers');
    return (res.data['workers'] as List<dynamic>)
        .map((w) => AgencyWorker.fromJson(w as Map<String, dynamic>))
        .toList();
  }

  Future<AgencyWorker> worker(String id) async {
    final res = await _dio.get('/api/agency/workers/$id');
    return AgencyWorker.fromJson(res.data['worker'] as Map<String, dynamic>);
  }

  Future<AgencyWorker> createWorker({
    required String name,
    required String email,
    String? phone,
    required String county,
    String? town,
    String? countyId,
    String? constituencyId,
    String? townId,
    String? bio,
    required List<String> categoryIds,
    List<String>? specializationIds,
    int? experienceYears,
    String? availabilityType,
  }) async {
    final res = await _dio.post('/api/agency/workers', data: {
      'name': name,
      'email': email,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'county': county,
      if (town != null && town.isNotEmpty) 'town': town,
      if (countyId != null) 'countyId': countyId,
      if (constituencyId != null) 'constituencyId': constituencyId,
      if (townId != null) 'townId': townId,
      if (bio != null && bio.isNotEmpty) 'bio': bio,
      'categoryIds': categoryIds,
      if (specializationIds != null) 'specializationIds': specializationIds,
      if (experienceYears != null) 'experienceYears': experienceYears,
      if (availabilityType != null) 'availabilityType': availabilityType,
    });
    return AgencyWorker.fromJson(res.data['worker'] as Map<String, dynamic>);
  }

  Future<AgencyWorker> updateWorker(
    String id, {
    String? bio,
    required String county,
    String? town,
    String? countyId,
    String? constituencyId,
    String? townId,
    required List<String> categoryIds,
    List<String>? specializationIds,
    int? experienceYears,
    String? availabilityType,
  }) async {
    final res = await _dio.put('/api/agency/workers/$id', data: {
      if (bio != null) 'bio': bio,
      'county': county,
      if (town != null && town.isNotEmpty) 'town': town,
      if (countyId != null) 'countyId': countyId,
      if (constituencyId != null) 'constituencyId': constituencyId,
      if (townId != null) 'townId': townId,
      'categoryIds': categoryIds,
      if (specializationIds != null) 'specializationIds': specializationIds,
      if (experienceYears != null) 'experienceYears': experienceYears,
      if (availabilityType != null) 'availabilityType': availabilityType,
    });
    return AgencyWorker.fromJson(res.data['worker'] as Map<String, dynamic>);
  }

  Future<bool> setWorkerOnline(String id, bool isOnline) async {
    final res = await _dio.post('/api/agency/workers/$id/online', data: {'isOnline': isOnline});
    return res.data['isOnline'] as bool;
  }

  // --- Pickers ---

  Future<List<CategoryMainCategory>> categoryTree() async {
    final res = await _dio.get('/api/categories/tree');
    return (res.data['mainCategories'] as List<dynamic>)
        .map((m) => CategoryMainCategory.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  Future<List<LocationCounty>> locationTree() async {
    final res = await _dio.get('/api/locations/tree');
    return (res.data['counties'] as List<dynamic>)
        .map((c) => LocationCounty.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  // --- Agency/company profile ---

  Future<CompanyProfile?> companyProfile() async {
    final res = await _dio.get('/api/company-profile');
    final profile = res.data['profile'];
    if (profile == null) return null;
    return CompanyProfile.fromJson(profile as Map<String, dynamic>);
  }

  Future<CompanyProfile> updateCompanyProfile({
    required String companyName,
    String? registrationNumber,
    String? industry,
  }) async {
    final res = await _dio.put('/api/company-profile', data: {
      'companyName': companyName,
      if (registrationNumber != null) 'registrationNumber': registrationNumber,
      if (industry != null) 'industry': industry,
    });
    return CompanyProfile.fromJson(res.data['profile'] as Map<String, dynamic>);
  }
}
