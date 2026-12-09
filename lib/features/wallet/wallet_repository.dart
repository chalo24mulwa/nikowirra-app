import 'dart:async';

import '../../core/api_client.dart';
import 'models.dart';

/// Real M-Pesa Daraja sandbox wallet funding. The wallet is only ever
/// credited server-side once Safaricom's callback confirms payment — this
/// repository only starts the push and polls for the result, matching
/// docs/api-contract.md's Phase 5 section.
class WalletRepository {
  WalletRepository._();
  static final instance = WalletRepository._();

  Future<WalletSummary> summary() async {
    final res = await ApiClient.instance.dio.get('/api/wallet');
    return WalletSummary.fromJson(res.data as Map<String, dynamic>);
  }

  Future<String> initiateTopUp({required num amount, required String phone}) async {
    final res = await ApiClient.instance.dio.post('/api/mpesa/stk-push', data: {
      'purpose': 'WALLET_TOPUP',
      'amount': amount,
      'phone': phone,
    });
    return res.data['checkoutRequestId'] as String;
  }

  Future<StkStatus> checkStatus(String checkoutRequestId) async {
    final res = await ApiClient.instance.dio.get(
      '/api/mpesa/status',
      queryParameters: {'checkoutRequestId': checkoutRequestId},
    );
    return StkStatus.fromJson(res.data as Map<String, dynamic>);
  }

  /// Polls every 2s (matching the website) until the push resolves or the
  /// 60s window passes. Throws if the payment failed or timed out.
  Future<StkStatus> pollUntilDone(String checkoutRequestId) async {
    for (var attempt = 0; attempt < 30; attempt++) {
      await Future.delayed(const Duration(seconds: 2));
      final status = await checkStatus(checkoutRequestId);
      if (status.status == 'SUCCESS') return status;
      if (status.status == 'FAILED') {
        throw Exception(status.resultDesc?.isNotEmpty == true ? status.resultDesc : 'Payment was not completed.');
      }
    }
    throw Exception('Payment timed out. If you completed it on your phone, refresh in a moment.');
  }
}
