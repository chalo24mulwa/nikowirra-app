class WalletTransaction {
  final String id;
  final String type;
  final int amount;
  final int newBalance;
  final DateTime createdAt;

  WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.newBalance,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
        id: json['id'] as String,
        type: json['type'] as String,
        amount: json['amount'] as int,
        newBalance: json['newBalance'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class WalletSummary {
  final int balance;
  final int totalSpent;
  final List<WalletTransaction> transactions;

  WalletSummary({required this.balance, required this.totalSpent, required this.transactions});

  factory WalletSummary.fromJson(Map<String, dynamic> json) => WalletSummary(
        balance: json['balance'] as int,
        totalSpent: json['totalSpent'] as int,
        transactions: (json['transactions'] as List<dynamic>)
            .map((t) => WalletTransaction.fromJson(t as Map<String, dynamic>))
            .toList(),
      );
}

/// Result of polling /api/mpesa/status until it leaves PENDING.
class StkStatus {
  final String status; // PENDING | SUCCESS | FAILED
  final String? resultDesc;
  final String? mpesaReceiptNumber;
  final int amount;

  StkStatus({required this.status, this.resultDesc, this.mpesaReceiptNumber, required this.amount});

  factory StkStatus.fromJson(Map<String, dynamic> json) => StkStatus(
        status: json['status'] as String,
        resultDesc: json['resultDesc'] as String?,
        mpesaReceiptNumber: json['mpesaReceiptNumber'] as String?,
        amount: json['amount'] as int,
      );
}
