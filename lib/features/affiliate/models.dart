/// Affiliate program models — mirror the WIRRA website's
/// `/api/affiliates/me*` response shapes exactly (see
/// src/app/api/affiliates/me/route.ts and its referrals/campaigns/payouts
/// siblings in the website repo).
class AffiliateProfile {
  final String status; // PENDING | APPROVED | REJECTED | SUSPENDED
  final String? businessName;
  final String? referralCode;
  final String payoutPhone;
  final String? rejectionReason;

  AffiliateProfile({
    required this.status,
    this.businessName,
    this.referralCode,
    required this.payoutPhone,
    this.rejectionReason,
  });

  factory AffiliateProfile.fromJson(Map<String, dynamic> json) => AffiliateProfile(
        status: json['status'] as String,
        businessName: json['businessName'] as String?,
        referralCode: json['referralCode'] as String?,
        payoutPhone: json['payoutPhone'] as String? ?? '',
        rejectionReason: json['rejectionReason'] as String?,
      );
}

class AffiliateStats {
  final int totalReferrals;
  final int eligibleReferrals;
  final int pendingReferrals;
  final int ineligibleReferrals;
  final int conversionRate; // percent, already rounded server-side
  final int commissionEarned;
  final int commissionPending;
  final int commissionApproved;
  final int commissionPaid;

  AffiliateStats({
    required this.totalReferrals,
    required this.eligibleReferrals,
    required this.pendingReferrals,
    required this.ineligibleReferrals,
    required this.conversionRate,
    required this.commissionEarned,
    required this.commissionPending,
    required this.commissionApproved,
    required this.commissionPaid,
  });

  factory AffiliateStats.fromJson(Map<String, dynamic> json) => AffiliateStats(
        totalReferrals: json['totalReferrals'] as int,
        eligibleReferrals: json['eligibleReferrals'] as int,
        pendingReferrals: json['pendingReferrals'] as int,
        ineligibleReferrals: json['ineligibleReferrals'] as int,
        conversionRate: json['conversionRate'] as int,
        commissionEarned: json['commissionEarned'] as int,
        commissionPending: json['commissionPending'] as int,
        commissionApproved: json['commissionApproved'] as int,
        commissionPaid: json['commissionPaid'] as int,
      );
}

class AffiliateMe {
  final AffiliateProfile affiliate;
  final AffiliateStats stats;

  AffiliateMe({required this.affiliate, required this.stats});

  factory AffiliateMe.fromJson(Map<String, dynamic> json) => AffiliateMe(
        affiliate: AffiliateProfile.fromJson(json['affiliate'] as Map<String, dynamic>),
        stats: AffiliateStats.fromJson(json['stats'] as Map<String, dynamic>),
      );
}

class ReferralCommission {
  final int amount;
  final String status; // PENDING | APPROVED | PAID | REVERSED

  ReferralCommission({required this.amount, required this.status});

  factory ReferralCommission.fromJson(Map<String, dynamic> json) => ReferralCommission(
        amount: json['amount'] as int,
        status: json['status'] as String,
      );
}

class AffiliateReferral {
  final String id;
  final String memberName;
  final String membershipType;
  final String status; // PENDING | ELIGIBLE | INELIGIBLE
  final String? campaign;
  final DateTime createdAt;
  final DateTime? eligibleAt;
  final ReferralCommission? commission;

  AffiliateReferral({
    required this.id,
    required this.memberName,
    required this.membershipType,
    required this.status,
    this.campaign,
    required this.createdAt,
    this.eligibleAt,
    this.commission,
  });

  factory AffiliateReferral.fromJson(Map<String, dynamic> json) => AffiliateReferral(
        id: json['id'] as String,
        memberName: json['memberName'] as String,
        membershipType: json['membershipType'] as String,
        status: json['status'] as String,
        campaign: json['campaign'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        eligibleAt: json['eligibleAt'] != null ? DateTime.parse(json['eligibleAt'] as String) : null,
        commission: json['commission'] != null
            ? ReferralCommission.fromJson(json['commission'] as Map<String, dynamic>)
            : null,
      );
}

class AffiliateCampaign {
  final String id;
  final String name;
  final String slug;
  final String? description;

  AffiliateCampaign({required this.id, required this.name, required this.slug, this.description});

  factory AffiliateCampaign.fromJson(Map<String, dynamic> json) => AffiliateCampaign(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        description: json['description'] as String?,
      );
}

class AffiliatePayout {
  final String id;
  final int amount;
  final String method; // MPESA | MANUAL
  final String? receiptNumber;
  final String? note;
  final int commissionCount;
  final DateTime createdAt;

  AffiliatePayout({
    required this.id,
    required this.amount,
    required this.method,
    this.receiptNumber,
    this.note,
    required this.commissionCount,
    required this.createdAt,
  });

  factory AffiliatePayout.fromJson(Map<String, dynamic> json) => AffiliatePayout(
        id: json['id'] as String,
        amount: json['amount'] as int,
        method: json['method'] as String,
        receiptNumber: json['receiptNumber'] as String?,
        note: json['note'] as String?,
        commissionCount: json['commissionCount'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
