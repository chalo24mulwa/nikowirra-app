class SessionUser {
  final String id;
  final String name;
  final String email;
  final String role; // CUSTOMER | PROFESSIONAL | ADMIN | AFFILIATE
  final String accountKind; // INDIVIDUAL | COMPANY

  const SessionUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.accountKind,
  });

  factory SessionUser.fromJson(Map<String, dynamic> json) => SessionUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
        accountKind: json['accountKind'] as String,
      );
}
