import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import 'models.dart';

/// Thrown by [AffiliateRepository.me] when the logged-in Customer or
/// Professional hasn't applied to the affiliate program yet. The website's
/// `requireAffiliate()` guard (shared by every `/api/affiliates/me*` route)
/// answers that case with a 403 ("You don't have an affiliate profile
/// yet."), and `/api/affiliates/me` additionally has its own belt-and-braces
/// 404 ("Affiliate profile not found.") check — this repository treats
/// either as "not an affiliate yet" rather than a load failure, so the UI
/// can route to the apply form instead of an error view.
class NotAnAffiliateException implements Exception {}

/// All calls here hit the shared WIRRA backend directly — see
/// docs/api-contract.md for the exact request/response shapes.
class AffiliateRepository {
  AffiliateRepository._();
  static final instance = AffiliateRepository._();

  bool _isNotAffiliateError(DioException e) {
    final status = e.response?.statusCode;
    return status == 404 || status == 403;
  }

  Future<AffiliateMe> me() async {
    try {
      final res = await ApiClient.instance.dio.get('/api/affiliates/me');
      return AffiliateMe.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (_isNotAffiliateError(e)) throw NotAnAffiliateException();
      rethrow;
    }
  }

  Future<List<AffiliateReferral>> referrals() async {
    final res = await ApiClient.instance.dio.get('/api/affiliates/me/referrals');
    return (res.data['referrals'] as List<dynamic>)
        .map((r) => AffiliateReferral.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<AffiliateCampaign>> campaigns() async {
    final res = await ApiClient.instance.dio.get('/api/affiliates/me/campaigns');
    return (res.data['campaigns'] as List<dynamic>)
        .map((c) => AffiliateCampaign.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  Future<List<AffiliatePayout>> payouts() async {
    final res = await ApiClient.instance.dio.get('/api/affiliates/me/payouts');
    return (res.data['payouts'] as List<dynamic>)
        .map((p) => AffiliatePayout.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/affiliates/apply-existing — attaches an affiliate profile to
  /// the caller's existing Customer/Professional account. `businessName` is
  /// backfilled server-side from the user's company profile, so only the
  /// M-Pesa payout number is required here.
  Future<void> applyExisting({required String payoutPhone}) async {
    await ApiClient.instance.dio.post('/api/affiliates/apply-existing', data: {
      'payoutPhone': payoutPhone,
    });
  }
}
