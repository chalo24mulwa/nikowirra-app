/// Models for the customer-side "Hire Workers" feature — a job posting
/// (HiringRequest) a customer sends to one or more professionals
/// (HiringRequestRecipient), who can accept/decline it from
/// lib/features/hiring/hiring_invitations_screen.dart. This is distinct
/// from the service-request/quotation flow in lib/features/requests/.
///
/// Mirrors prisma/schema.prisma `model HiringRequest` / `model
/// HiringRequestRecipient` and the JSON shapes returned by
/// GET/POST /api/hiring-requests and GET /api/hiring-requests/[id] (see
/// src/app/api/hiring-requests/route.ts and .../[id]/route.ts).
library;

/// One professional invited on a [HiringRequest]. `status` mirrors Prisma's
/// `HiringRecipientStatus` enum (PENDING | VIEWED | ACCEPTED | DECLINED).
class HiringRequestRecipient {
  final String id;
  final String professionalId;
  final String professionalName;
  final bool professionalVerified;
  final String status;
  final DateTime? respondedAt;

  const HiringRequestRecipient({
    required this.id,
    required this.professionalId,
    required this.professionalName,
    this.professionalVerified = false,
    required this.status,
    this.respondedAt,
  });

  factory HiringRequestRecipient.fromJson(Map<String, dynamic> json) {
    final professional = json['professional'] as Map<String, dynamic>?;
    final user = professional?['user'] as Map<String, dynamic>?;
    return HiringRequestRecipient(
      id: json['id'] as String,
      professionalId: json['professionalId'] as String,
      professionalName: user?['name'] as String? ?? 'Professional',
      professionalVerified: professional?['verified'] as bool? ?? false,
      status: json['status'] as String? ?? 'PENDING',
      respondedAt: json['respondedAt'] != null ? DateTime.tryParse(json['respondedAt'] as String) : null,
    );
  }
}

/// A customer's hiring request (job posting). `status` mirrors Prisma's
/// `HiringRequestStatus` enum (DRAFT | PENDING_FUNDING | SENT | CLOSED |
/// CANCELLED | EXPIRED). `employmentType` mirrors `EmploymentType`
/// (CONTRACT | PERMANENT).
class HiringRequest {
  final String id;
  final String employmentType;
  final String jobTitle;
  final String jobDescription;
  final int numberRequired;
  final String workLocationCounty;
  final String? workLocationTown;
  final String? workLocationCountyId;
  final String? workLocationConstituencyId;
  final String? workLocationTownId;
  final String salaryOrPayment;
  final String? workingHours;
  final DateTime? startDate;
  final int? contractDurationDays;
  final String? requiredQualifications;
  final String? additionalInstructions;
  final String status;
  final int feeAmount;
  final bool chargeProcessed;
  final DateTime createdAt;
  final List<HiringRequestRecipient> recipients;

  const HiringRequest({
    required this.id,
    required this.employmentType,
    required this.jobTitle,
    required this.jobDescription,
    required this.numberRequired,
    required this.workLocationCounty,
    this.workLocationTown,
    this.workLocationCountyId,
    this.workLocationConstituencyId,
    this.workLocationTownId,
    required this.salaryOrPayment,
    this.workingHours,
    this.startDate,
    this.contractDurationDays,
    this.requiredQualifications,
    this.additionalInstructions,
    required this.status,
    required this.feeAmount,
    this.chargeProcessed = false,
    required this.createdAt,
    this.recipients = const [],
  });

  int get acceptedCount => recipients.where((r) => r.status == 'ACCEPTED').length;
  int get declinedCount => recipients.where((r) => r.status == 'DECLINED').length;
  int get pendingCount => recipients.length - acceptedCount - declinedCount;

  /// Cancel/close are only valid while the request is still live — see
  /// POST /api/hiring-requests/[id]/cancel and .../close, both of which
  /// no-op once the status is CLOSED or CANCELLED, and the website's
  /// HiringRequestDetail.tsx, which only renders the buttons for SENT or
  /// PENDING_FUNDING.
  bool get canCancelOrClose => status == 'SENT' || status == 'PENDING_FUNDING';

  /// Resume (retry dispatch once the wallet is funded) is only valid from
  /// PENDING_FUNDING — see POST /api/hiring-requests/[id]/resume.
  bool get canResume => status == 'PENDING_FUNDING';

  factory HiringRequest.fromJson(Map<String, dynamic> json) => HiringRequest(
        id: json['id'] as String,
        employmentType: json['employmentType'] as String? ?? 'CONTRACT',
        jobTitle: json['jobTitle'] as String,
        jobDescription: json['jobDescription'] as String,
        numberRequired: json['numberRequired'] as int? ?? 1,
        workLocationCounty: json['workLocationCounty'] as String,
        workLocationTown: json['workLocationTown'] as String?,
        workLocationCountyId: json['workLocationCountyId'] as String?,
        workLocationConstituencyId: json['workLocationConstituencyId'] as String?,
        workLocationTownId: json['workLocationTownId'] as String?,
        salaryOrPayment: json['salaryOrPayment'] as String,
        workingHours: json['workingHours'] as String?,
        startDate: json['startDate'] != null ? DateTime.tryParse(json['startDate'] as String) : null,
        contractDurationDays: json['contractDurationDays'] as int?,
        requiredQualifications: json['requiredQualifications'] as String?,
        additionalInstructions: json['additionalInstructions'] as String?,
        status: json['status'] as String? ?? 'SENT',
        feeAmount: json['feeAmount'] as int? ?? 0,
        chargeProcessed: json['chargeProcessed'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        recipients: (json['recipients'] as List<dynamic>? ?? [])
            .map((r) => HiringRequestRecipient.fromJson(r as Map<String, dynamic>))
            .toList(),
      );
}
