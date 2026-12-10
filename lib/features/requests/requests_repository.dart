import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// docs/api-contract.md for the exact request/response shapes.
class RequestsRepository {
  RequestsRepository._();
  static final instance = RequestsRepository._();

  Future<List<ServiceCategory>> categories() async {
    final res = await ApiClient.instance.dio.get('/api/categories');
    return (res.data['categories'] as List<dynamic>)
        .map((c) => ServiceCategory.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  // --- Customer side ---

  Future<ServiceRequest> createRequest({
    required String categoryId,
    required String description,
    required String county,
    String? town,
    double? latitude,
    double? longitude,
    List<String> photoUrls = const [],
    double? budgetAmount,
    String? budgetMethod,
  }) async {
    final res = await ApiClient.instance.dio.post('/api/requests', data: {
      'categoryId': categoryId,
      'description': description,
      'county': county,
      if (town != null && town.isNotEmpty) 'town': town,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'photoUrls': photoUrls,
      if (budgetAmount != null) 'budgetAmount': budgetAmount,
      if (budgetAmount != null) 'budgetMethod': budgetMethod ?? 'PER_JOB',
    });
    return ServiceRequest.fromJson(res.data['request'] as Map<String, dynamic>);
  }

  Future<List<ServiceRequest>> myRequests() async {
    final res = await ApiClient.instance.dio.get('/api/requests');
    return (res.data['requests'] as List<dynamic>)
        .map((r) => ServiceRequest.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Richer than [myRequests]'s list entries — includes each quotation's
  /// professional (id, rating, verified, portfolio) so the customer can view
  /// their profile/qualifications before accepting, matching the website's
  /// RequestDetail.tsx.
  Future<ServiceRequest> requestDetail(String requestId) async {
    final res = await ApiClient.instance.dio.get('/api/requests/$requestId');
    return ServiceRequest.fromJson(res.data['request'] as Map<String, dynamic>);
  }

  Future<List<Quotation>> pendingPopups() async {
    final res = await ApiClient.instance.dio.get('/api/quotations/pending-popups');
    return (res.data['quotations'] as List<dynamic>)
        .map((q) => Quotation.fromJson(q as Map<String, dynamic>))
        .toList();
  }

  Future<void> acceptQuotation(String quotationId) async {
    await ApiClient.instance.dio.post('/api/quotations/$quotationId/accept');
  }

  Future<void> declineQuotation(String quotationId) async {
    await ApiClient.instance.dio.post('/api/quotations/$quotationId/decline');
  }

  // --- Professional side ---

  Future<List<ServiceRequest>> nearbyRequests() async {
    final res = await ApiClient.instance.dio.get('/api/requests/nearby');
    return (res.data['requests'] as List<dynamic>)
        .map((r) => ServiceRequest.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<void> declineNearbyRequest(String requestId) async {
    await ApiClient.instance.dio.post('/api/requests/$requestId/decline');
  }

  Future<void> submitQuotation({
    required String requestId,
    double? amount,
    required String pricingMethod,
    String? estimatedCompletion,
    String? message,
  }) async {
    await ApiClient.instance.dio.post('/api/requests/$requestId/quotations', data: {
      if (amount != null) 'amount': amount,
      'pricingMethod': pricingMethod,
      if (estimatedCompletion != null && estimatedCompletion.isNotEmpty) 'estimatedCompletion': estimatedCompletion,
      if (message != null && message.isNotEmpty) 'message': message,
    });
  }

  Future<bool> isOnline() async {
    final res = await ApiClient.instance.dio.get('/api/professionals/me/online');
    return res.data['isOnline'] as bool;
  }

  Future<bool> setOnline(bool isOnline) async {
    final res = await ApiClient.instance.dio.post('/api/professionals/me/online', data: {'isOnline': isOnline});
    return res.data['isOnline'] as bool;
  }
}
