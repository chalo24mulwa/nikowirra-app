class HiringInvitation {
  final String recipientId;
  final String hiringRequestId;
  final String jobTitle;
  final String jobDescription;
  final String status; // PENDING | VIEWED | ACCEPTED | DECLINED
  final String hiringRequestStatus; // SENT | CLOSED | CANCELLED
  final String employerName;
  final String salaryOrPayment;
  final String workLocationCounty;
  final DateTime createdAt;

  HiringInvitation({
    required this.recipientId,
    required this.hiringRequestId,
    required this.jobTitle,
    required this.jobDescription,
    required this.status,
    required this.hiringRequestStatus,
    required this.employerName,
    required this.salaryOrPayment,
    required this.workLocationCounty,
    required this.createdAt,
  });

  factory HiringInvitation.fromJson(Map<String, dynamic> json) {
    final hiringRequest = json['hiringRequest'] as Map<String, dynamic>;
    final employer = hiringRequest['employer'] as Map<String, dynamic>?;
    final companyProfile = employer?['companyProfile'] as Map<String, dynamic>?;
    return HiringInvitation(
      recipientId: json['id'] as String,
      hiringRequestId: hiringRequest['id'] as String,
      jobTitle: hiringRequest['jobTitle'] as String,
      jobDescription: hiringRequest['jobDescription'] as String,
      status: json['status'] as String,
      hiringRequestStatus: hiringRequest['status'] as String,
      employerName: companyProfile?['companyName'] as String? ?? employer?['name'] as String? ?? 'Employer',
      salaryOrPayment: hiringRequest['salaryOrPayment'] as String,
      workLocationCounty: hiringRequest['workLocationCounty'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
