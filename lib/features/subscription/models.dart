/// Per-plan pricing entry, as returned by GET /api/subscription's `pricing`
/// map (see platform-settings.ts's planPricing()). FREE always has
/// originalPrice/effectivePrice 0 and promoActive false.
class PlanPricing {
  final num originalPrice;
  final num effectivePrice;
  final bool promoActive;
  final num percentOff;

  PlanPricing({
    required this.originalPrice,
    required this.effectivePrice,
    required this.promoActive,
    required this.percentOff,
  });

  factory PlanPricing.fromJson(Map<String, dynamic> json) => PlanPricing(
        originalPrice: json['originalPrice'] as num,
        effectivePrice: json['effectivePrice'] as num,
        promoActive: json['promoActive'] as bool,
        percentOff: json['percentOff'] as num,
      );
}

/// The professional's current subscription, as returned by
/// credits.ts's getSubscriptionSummary() — `subscription` in the
/// GET /api/subscription response, and also returned from the plan-change
/// endpoint on success.
class SubscriptionSummary {
  final String plan; // FREE | STANDARD | PROFESSIONAL | BUSINESS
  final int creditsUsed;
  final int creditsLimit;
  final bool unlimited;
  final int creditsRemaining;
  final DateTime? periodEnd;

  SubscriptionSummary({
    required this.plan,
    required this.creditsUsed,
    required this.creditsLimit,
    required this.unlimited,
    required this.creditsRemaining,
    this.periodEnd,
  });

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) => SubscriptionSummary(
        plan: json['plan'] as String,
        creditsUsed: json['creditsUsed'] as int,
        creditsLimit: json['creditsLimit'] as int,
        unlimited: json['unlimited'] as bool,
        creditsRemaining: json['creditsRemaining'] as int,
        periodEnd: json['periodEnd'] != null ? DateTime.tryParse(json['periodEnd'] as String) : null,
      );
}

/// Full payload of GET /api/subscription.
class SubscriptionData {
  final SubscriptionSummary subscription;
  final num walletBalance;
  final Map<String, PlanPricing> pricing;
  final String? subscriptionPromoLabel;

  SubscriptionData({
    required this.subscription,
    required this.walletBalance,
    required this.pricing,
    this.subscriptionPromoLabel,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) => SubscriptionData(
        subscription: SubscriptionSummary.fromJson(json['subscription'] as Map<String, dynamic>),
        walletBalance: json['walletBalance'] as num,
        pricing: (json['pricing'] as Map<String, dynamic>)
            .map((key, value) => MapEntry(key, PlanPricing.fromJson(value as Map<String, dynamic>))),
        subscriptionPromoLabel: json['subscriptionPromoLabel'] as String?,
      );
}
