/// Mirrors the nested shape returned under `profile` by
/// GET /api/professionals/{id} (see
/// src/app/api/professionals/[id]/route.ts), which includes the Prisma
/// relations: user, categories (via ProfessionalCategory -> ServiceCategory),
/// specializations (via ProfessionalSpecialization -> Specialization),
/// credentials, portfolioPhotos and reviewsReceived (with customer name).
class ProfileCategory {
  final String id;
  final String name;
  final String? icon;

  const ProfileCategory({required this.id, required this.name, this.icon});

  factory ProfileCategory.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>;
    return ProfileCategory(
      id: category['id'] as String,
      name: category['name'] as String,
      icon: category['icon'] as String?,
    );
  }
}

class ProfileSpecialization {
  final String id;
  final String name;

  const ProfileSpecialization({required this.id, required this.name});

  factory ProfileSpecialization.fromJson(Map<String, dynamic> json) {
    final specialization = json['specialization'] as Map<String, dynamic>;
    return ProfileSpecialization(id: specialization['id'] as String, name: specialization['name'] as String);
  }
}

class ProfileCredential {
  final String id;
  final String title;
  final String fileUrl;
  final DateTime createdAt;

  const ProfileCredential({required this.id, required this.title, required this.fileUrl, required this.createdAt});

  factory ProfileCredential.fromJson(Map<String, dynamic> json) => ProfileCredential(
        id: json['id'] as String,
        title: json['title'] as String,
        fileUrl: json['fileUrl'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class ProfilePortfolioPhoto {
  final String id;
  final String url;
  final String? caption;
  final DateTime createdAt;

  const ProfilePortfolioPhoto({required this.id, required this.url, this.caption, required this.createdAt});

  factory ProfilePortfolioPhoto.fromJson(Map<String, dynamic> json) => ProfilePortfolioPhoto(
        id: json['id'] as String,
        url: json['url'] as String,
        caption: json['caption'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class ProfileReview {
  final String id;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String? customerName;

  const ProfileReview({
    required this.id,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.customerName,
  });

  factory ProfileReview.fromJson(Map<String, dynamic> json) => ProfileReview(
        id: json['id'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        customerName: (json['customer'] as Map<String, dynamic>?)?['name'] as String?,
      );
}

class ProfessionalProfileDetail {
  final String id;
  final String name;
  final String? bio;
  final String county;
  final String? town;
  final int? experienceYears;
  final String? availabilityType;
  final double serviceRadiusKm;
  final bool isOnline;
  final double ratingAvg;
  final int ratingCount;
  final bool verified;
  final DateTime createdAt;
  final List<ProfileCategory> categories;
  final List<ProfileSpecialization> specializations;
  final List<ProfileCredential> credentials;
  final List<ProfilePortfolioPhoto> portfolioPhotos;
  final List<ProfileReview> reviews;

  const ProfessionalProfileDetail({
    required this.id,
    required this.name,
    this.bio,
    required this.county,
    this.town,
    this.experienceYears,
    this.availabilityType,
    this.serviceRadiusKm = 15,
    this.isOnline = false,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.verified = false,
    required this.createdAt,
    this.categories = const [],
    this.specializations = const [],
    this.credentials = const [],
    this.portfolioPhotos = const [],
    this.reviews = const [],
  });

  factory ProfessionalProfileDetail.fromJson(Map<String, dynamic> json) => ProfessionalProfileDetail(
        id: json['id'] as String,
        name: (json['user'] as Map<String, dynamic>?)?['name'] as String? ?? 'Professional',
        bio: json['bio'] as String?,
        county: json['county'] as String,
        town: json['town'] as String?,
        experienceYears: json['experienceYears'] as int?,
        availabilityType: json['availabilityType'] as String?,
        serviceRadiusKm: (json['serviceRadiusKm'] as num?)?.toDouble() ?? 15,
        isOnline: json['isOnline'] as bool? ?? false,
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: json['ratingCount'] as int? ?? 0,
        verified: json['verified'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        categories: (json['categories'] as List<dynamic>? ?? [])
            .map((c) => ProfileCategory.fromJson(c as Map<String, dynamic>))
            .toList(),
        specializations: (json['specializations'] as List<dynamic>? ?? [])
            .map((s) => ProfileSpecialization.fromJson(s as Map<String, dynamic>))
            .toList(),
        credentials: (json['credentials'] as List<dynamic>? ?? [])
            .map((c) => ProfileCredential.fromJson(c as Map<String, dynamic>))
            .toList(),
        portfolioPhotos: (json['portfolioPhotos'] as List<dynamic>? ?? [])
            .map((p) => ProfilePortfolioPhoto.fromJson(p as Map<String, dynamic>))
            .toList(),
        reviews: (json['reviewsReceived'] as List<dynamic>? ?? [])
            .map((r) => ProfileReview.fromJson(r as Map<String, dynamic>))
            .toList(),
      );
}
