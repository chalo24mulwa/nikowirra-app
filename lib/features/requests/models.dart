import 'dart:convert';

class Quotation {
  final String id;
  final String requestId;
  final double amount;
  final String pricingMethod; // PER_HOUR | PER_JOB
  final String? estimatedCompletion;
  final String? message;
  final String status; // PENDING | ACCEPTED | DECLINED
  final String? professionalName;
  final DateTime createdAt;

  Quotation({
    required this.id,
    required this.requestId,
    required this.amount,
    required this.pricingMethod,
    this.estimatedCompletion,
    this.message,
    required this.status,
    this.professionalName,
    required this.createdAt,
  });

  factory Quotation.fromJson(Map<String, dynamic> json) => Quotation(
        id: json['id'] as String,
        requestId: json['requestId'] as String,
        amount: (json['amount'] as num).toDouble(),
        pricingMethod: json['pricingMethod'] as String,
        estimatedCompletion: json['estimatedCompletion'] as String?,
        message: json['message'] as String?,
        status: json['status'] as String,
        professionalName: (json['professional'] as Map<String, dynamic>?)?['user']?['name'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  String get priceLabel =>
      'KSh ${amount.toStringAsFixed(0)} / ${pricingMethod == 'PER_HOUR' ? 'Hour' : 'Job'}';
}

class ServiceRequest {
  final String id;
  final String categoryId;
  final String? categoryName;
  final String description;
  final String county;
  final String? town;
  final double? latitude;
  final double? longitude;
  final double? budgetAmount;
  final String? budgetMethod;
  final String status;
  final DateTime createdAt;
  final List<String> photoUrls;
  final List<Quotation> quotations;
  final double? distanceKm;

  ServiceRequest({
    required this.id,
    required this.categoryId,
    this.categoryName,
    required this.description,
    required this.county,
    this.town,
    this.latitude,
    this.longitude,
    this.budgetAmount,
    this.budgetMethod,
    required this.status,
    required this.createdAt,
    this.photoUrls = const [],
    this.quotations = const [],
    this.distanceKm,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    List<String> photos = const [];
    final rawPhotos = json['photoUrls'];
    if (rawPhotos is String) {
      try {
        photos = (jsonDecode(rawPhotos) as List).cast<String>();
      } catch (_) {}
    } else if (rawPhotos is List) {
      photos = rawPhotos.cast<String>();
    }
    return ServiceRequest(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: (json['category'] as Map<String, dynamic>?)?['name'] as String?,
      description: json['description'] as String,
      county: json['county'] as String,
      town: json['town'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      budgetAmount: (json['budgetAmount'] as num?)?.toDouble(),
      budgetMethod: json['budgetMethod'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      photoUrls: photos,
      quotations: (json['quotations'] as List<dynamic>? ?? [])
          .map((q) => Quotation.fromJson(q as Map<String, dynamic>))
          .toList(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

class ServiceCategory {
  final String id;
  final String name;
  const ServiceCategory({required this.id, required this.name});

  factory ServiceCategory.fromJson(Map<String, dynamic> json) =>
      ServiceCategory(id: json['id'] as String, name: json['name'] as String);
}
