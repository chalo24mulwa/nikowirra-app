import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import 'models.dart';

/// Thrown by [HiringRequestsRepository.create] when the hiring fee exceeds
/// the customer's WIRRA Coins balance.
///
/// Unlike [SubscriptionRepository.changePlan]'s HTTP 402 (see
/// lib/features/subscription/subscription_repository.dart's
/// `PlanChangeFundingRequired`), POST /api/hiring-requests responds with a
/// normal 200 even when underfunded: it still *creates* the hiring request
/// (status `PENDING_FUNDING`, no invitations dispatched) and returns
/// `{ hiringRequest, requiresFunding: true, feeAmount, walletBalance }` in
/// the body (see src/app/api/hiring-requests/route.ts). So this class is
/// thrown out of a successful response rather than a caught [DioException],
/// but otherwise mirrors `PlanChangeFundingRequired`'s shape/usage so UI
/// code can reuse the same top-up-then-retry pattern. Retry dispatch with
/// [HiringRequestsRepository.resume] once the wallet is funded.
class HiringFeeFundingRequired implements Exception {
  final String pendingRequestId;
  final num requiredAmount;
  final num walletBalance;
  final String message;

  HiringFeeFundingRequired({
    required this.pendingRequestId,
    required this.requiredAmount,
    required this.walletBalance,
    required this.message,
  });

  /// How much more the wallet needs before the hiring request can be sent.
  num get shortfall {
    final diff = requiredAmount - walletBalance;
    return diff > 0 ? diff : 0;
  }

  @override
  String toString() => message;
}

/// All calls here hit the shared WIRRA backend directly — see
/// src/app/api/hiring-requests/route.ts and
/// src/app/api/hiring-requests/[id]/{route,cancel/route,close/route,resume/route}.ts.
/// This is the customer-side "Hire Workers" flow (sending a job posting to
/// one or more professionals); it is unrelated to
/// lib/features/hiring/hiring_repository.dart, which is the
/// professional-side "respond to an invitation" flow.
class HiringRequestsRepository {
  HiringRequestsRepository._();
  static final instance = HiringRequestsRepository._();

  Dio get _dio => ApiClient.instance.dio;

  /// The customer's own hiring requests, newest first.
  Future<List<HiringRequest>> list() async {
    final res = await _dio.get('/api/hiring-requests');
    return (res.data['hiringRequests'] as List<dynamic>)
        .map((h) => HiringRequest.fromJson(h as Map<String, dynamic>))
        .toList();
  }

  Future<HiringRequest> detail(String id) async {
    final res = await _dio.get('/api/hiring-requests/$id');
    return HiringRequest.fromJson(res.data['hiringRequest'] as Map<String, dynamic>);
  }

  /// Creates and (funds permitting) sends a hiring request to
  /// [professionalIds]. Throws [HiringFeeFundingRequired] when the wallet
  /// balance is short — the request is still created in that case, so the
  /// caller should top up and call [resume] with
  /// `HiringFeeFundingRequired.pendingRequestId` rather than calling
  /// [create] again.
  Future<HiringRequest> create({
    required String employmentType,
    required String jobTitle,
    required String jobDescription,
    required int numberRequired,
    required String workLocationCounty,
    String? workLocationTown,
    String? workLocationCountyId,
    String? workLocationConstituencyId,
    String? workLocationTownId,
    required String salaryOrPayment,
    String? workingHours,
    String? startDate,
    int? contractDurationDays,
    String? requiredQualifications,
    String? additionalInstructions,
    required List<String> professionalIds,
  }) async {
    final res = await _dio.post('/api/hiring-requests', data: {
      'employmentType': employmentType,
      'jobTitle': jobTitle,
      'jobDescription': jobDescription,
      'numberRequired': numberRequired,
      'workLocationCounty': workLocationCounty,
      if (workLocationTown != null && workLocationTown.isNotEmpty) 'workLocationTown': workLocationTown,
      if (workLocationCountyId != null) 'workLocationCountyId': workLocationCountyId,
      if (workLocationConstituencyId != null) 'workLocationConstituencyId': workLocationConstituencyId,
      if (workLocationTownId != null) 'workLocationTownId': workLocationTownId,
      'salaryOrPayment': salaryOrPayment,
      if (workingHours != null && workingHours.isNotEmpty) 'workingHours': workingHours,
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (contractDurationDays != null) 'contractDurationDays': contractDurationDays,
      if (requiredQualifications != null && requiredQualifications.isNotEmpty)
        'requiredQualifications': requiredQualifications,
      if (additionalInstructions != null && additionalInstructions.isNotEmpty)
        'additionalInstructions': additionalInstructions,
      'professionalIds': professionalIds,
    });

    final data = res.data as Map<String, dynamic>;
    final hiringRequest = HiringRequest.fromJson(data['hiringRequest'] as Map<String, dynamic>);
    if (data['requiresFunding'] == true) {
      throw HiringFeeFundingRequired(
        pendingRequestId: hiringRequest.id,
        requiredAmount: (data['feeAmount'] as num?) ?? hiringRequest.feeAmount,
        walletBalance: (data['walletBalance'] as num?) ?? 0,
        message: 'Your WIRRA Coins balance is insufficient to send this hiring request right now.',
      );
    }
    return hiringRequest;
  }

  /// Retries dispatch for a `PENDING_FUNDING` request once the wallet has
  /// been topped up. If the balance is still short this throws a plain
  /// [DioException] (400) whose message already states the required/
  /// available amounts (see .../resume/route.ts) rather than a
  /// [HiringFeeFundingRequired] — callers should surface it with
  /// ApiException.fromDioError like any other API error.
  Future<HiringRequest> resume(String id) async {
    final res = await _dio.post('/api/hiring-requests/$id/resume');
    return HiringRequest.fromJson(res.data['hiringRequest'] as Map<String, dynamic>);
  }

  Future<HiringRequest> cancel(String id) async {
    final res = await _dio.post('/api/hiring-requests/$id/cancel');
    return HiringRequest.fromJson(res.data['hiringRequest'] as Map<String, dynamic>);
  }

  Future<HiringRequest> close(String id) async {
    final res = await _dio.post('/api/hiring-requests/$id/close');
    return HiringRequest.fromJson(res.data['hiringRequest'] as Map<String, dynamic>);
  }
}
