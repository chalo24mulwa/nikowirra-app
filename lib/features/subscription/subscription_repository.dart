import '../../core/api_client.dart';
import 'models.dart';
import 'package:dio/dio.dart';

/// Thrown when POST /api/subscription/plan responds 402 — the professional's
/// WIRRA Coins balance doesn't cover the plan's effective price. Carries
/// enough detail to drive an M-Pesa top-up for exactly the shortfall before
/// retrying the plan change.
class PlanChangeFundingRequired implements Exception {
  final num requiredAmount;
  final num walletBalance;
  final String message;

  PlanChangeFundingRequired({
    required this.requiredAmount,
    required this.walletBalance,
    required this.message,
  });

  /// How much more the wallet needs before the plan change can succeed.
  num get shortfall {
    final diff = requiredAmount - walletBalance;
    return diff > 0 ? diff : 0;
  }

  @override
  String toString() => message;
}

/// All calls here hit the shared WIRRA backend directly — see
/// src/app/api/subscription/route.ts and src/app/api/subscription/plan/route.ts.
class SubscriptionRepository {
  SubscriptionRepository._();
  static final instance = SubscriptionRepository._();

  Future<SubscriptionData> summary() async {
    final res = await ApiClient.instance.dio.get('/api/subscription');
    return SubscriptionData.fromJson(res.data as Map<String, dynamic>);
  }

  /// Pays for [plan] straight out of the professional's existing WIRRA
  /// Coins balance. Throws [PlanChangeFundingRequired] on HTTP 402 so the
  /// caller can top up the shortfall via M-Pesa and retry.
  Future<SubscriptionSummary> changePlan(String plan) async {
    try {
      final res = await ApiClient.instance.dio.post('/api/subscription/plan', data: {'plan': plan});
      return SubscriptionSummary.fromJson(res.data['subscription'] as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 402) {
        final data = e.response?.data;
        if (data is Map) {
          throw PlanChangeFundingRequired(
            requiredAmount: (data['requiredAmount'] as num?) ?? 0,
            walletBalance: (data['walletBalance'] as num?) ?? 0,
            message: (data['error'] as String?) ?? 'Insufficient WIRRA Coins balance for this plan.',
          );
        }
      }
      rethrow;
    }
  }
}
