/// Mirrors GET /api/bookings's response shape (`{ bookings }`), which
/// branches server-side by role:
///  - CUSTOMER: each booking includes `professional` (with `user.name` /
///    `phone` / `email`) and `review`.
///  - PROFESSIONAL: each booking includes `request.customer` (with `name` /
///    `phone` / `email`) and `review`.
/// Contact fields are redacted (null) by the server once a booking is
/// CANCELLED — this model just passes that through, it never re-derives it.
class BookingReview {
  final String id;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const BookingReview({
    required this.id,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory BookingReview.fromJson(Map<String, dynamic> json) => BookingReview(
        id: json['id'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Whoever the current user isn't — the professional's contact when viewed
/// as the customer, or the customer's contact when viewed as the
/// professional.
class BookingContact {
  final String name;
  final String? phone;
  final String? email;

  const BookingContact({required this.name, this.phone, this.email});

  factory BookingContact.fromJson(Map<String, dynamic> json) => BookingContact(
        name: json['name'] as String? ?? 'User',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
      );
}

class BookingQuotationSummary {
  final double? amount;
  final String pricingMethod; // PER_HOUR | PER_JOB | OPEN

  const BookingQuotationSummary({required this.amount, required this.pricingMethod});

  factory BookingQuotationSummary.fromJson(Map<String, dynamic> json) => BookingQuotationSummary(
        amount: (json['amount'] as num?)?.toDouble(),
        pricingMethod: json['pricingMethod'] as String,
      );

  String get priceLabel => pricingMethod == 'OPEN' || amount == null
      ? 'Open quote'
      : 'KSh ${amount!.toStringAsFixed(0)}${pricingMethod == 'PER_HOUR' ? ' / hr' : ''}';
}

class Booking {
  final String id;
  final String requestId;
  final String professionalId;
  final String status; // CONFIRMED | IN_PROGRESS | COMPLETED | CANCELLED
  final DateTime createdAt;
  final String categoryName;
  final String description;
  final BookingQuotationSummary quotation;

  /// Present (not null) only when the current user is the CUSTOMER.
  final BookingContact? professional;

  /// Present (not null) only when the current user is the PROFESSIONAL.
  final BookingContact? customer;

  final BookingReview? review;

  const Booking({
    required this.id,
    required this.requestId,
    required this.professionalId,
    required this.status,
    required this.createdAt,
    required this.categoryName,
    required this.description,
    required this.quotation,
    this.professional,
    this.customer,
    this.review,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final request = json['request'] as Map<String, dynamic>? ?? const {};
    final category = request['category'] as Map<String, dynamic>?;
    final professionalJson = json['professional'] as Map<String, dynamic>?;
    final professionalUser = professionalJson?['user'] as Map<String, dynamic>?;
    final customerJson = request['customer'] as Map<String, dynamic>?;
    final reviewJson = json['review'] as Map<String, dynamic>?;

    return Booking(
      id: json['id'] as String,
      requestId: json['requestId'] as String,
      professionalId: json['professionalId'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      categoryName: category?['name'] as String? ?? 'Service',
      description: request['description'] as String? ?? '',
      quotation: BookingQuotationSummary.fromJson(json['quotation'] as Map<String, dynamic>),
      professional: professionalUser != null
          ? BookingContact(
              name: professionalUser['name'] as String? ?? 'Professional',
              phone: professionalUser['phone'] as String?,
              email: professionalUser['email'] as String?,
            )
          : null,
      customer: customerJson != null ? BookingContact.fromJson(customerJson) : null,
      review: reviewJson != null ? BookingReview.fromJson(reviewJson) : null,
    );
  }
}
