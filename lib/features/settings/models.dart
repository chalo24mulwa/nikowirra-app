class AccountDetails {
  final String name;
  final String email;
  final String? phone;
  final bool emailVerified;
  final bool phoneVerified;
  final String? pendingEmail;
  final String? pendingPhone;

  const AccountDetails({
    required this.name,
    required this.email,
    required this.phone,
    required this.emailVerified,
    required this.phoneVerified,
    required this.pendingEmail,
    required this.pendingPhone,
  });

  factory AccountDetails.fromJson(Map<String, dynamic> json) => AccountDetails(
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String?,
        emailVerified: json['emailVerifiedAt'] != null,
        phoneVerified: json['phoneVerifiedAt'] != null,
        pendingEmail: json['pendingEmail'] as String?,
        pendingPhone: json['pendingPhone'] as String?,
      );
}
