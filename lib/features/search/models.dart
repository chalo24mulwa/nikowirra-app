/// Mirrors GET /api/professionals/search's response shape:
/// { professionals, total, page, pageSize, totalPages }, where each
/// professional is a ProfessionalCardData (see
/// src/lib/search-professionals.ts and src/components/ProfessionalCard.tsx).
class ProfessionalSearchResult {
  final String id;
  final String name;
  final String? bio;
  final String county;
  final String? town;
  final bool isOnline;
  final bool verified;
  final double ratingAvg;
  final int ratingCount;
  final List<String> categories;
  final double? distanceKm;
  final int? experienceYears;
  final String? availabilityType; // CASUAL | HOURLY | DAILY | PER_JOB | CONTRACT

  const ProfessionalSearchResult({
    required this.id,
    required this.name,
    this.bio,
    required this.county,
    this.town,
    this.isOnline = false,
    this.verified = false,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.categories = const [],
    this.distanceKm,
    this.experienceYears,
    this.availabilityType,
  });

  factory ProfessionalSearchResult.fromJson(Map<String, dynamic> json) => ProfessionalSearchResult(
        id: json['id'] as String,
        name: json['name'] as String,
        bio: json['bio'] as String?,
        county: json['county'] as String,
        town: json['town'] as String?,
        isOnline: json['isOnline'] as bool? ?? false,
        verified: json['verified'] as bool? ?? false,
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: json['ratingCount'] as int? ?? 0,
        categories: (json['categories'] as List<dynamic>? ?? []).cast<String>(),
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        experienceYears: json['experienceYears'] as int?,
        availabilityType: json['availabilityType'] as String?,
      );
}

class ProfessionalSearchPage {
  final List<ProfessionalSearchResult> professionals;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  const ProfessionalSearchPage({
    required this.professionals,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory ProfessionalSearchPage.fromJson(Map<String, dynamic> json) => ProfessionalSearchPage(
        professionals: (json['professionals'] as List<dynamic>)
            .map((p) => ProfessionalSearchResult.fromJson(p as Map<String, dynamic>))
            .toList(),
        total: json['total'] as int,
        page: json['page'] as int,
        pageSize: json['pageSize'] as int,
        totalPages: json['totalPages'] as int,
      );
}

/// The filter set accepted by GET /api/professionals/search. Kept as one
/// immutable value object so [ProfessionalResultsList] can compare old vs.
/// new filters (==) to know when to refetch from page 1.
class ProfessionalSearchFilters {
  final String? categoryId;
  final String? specializationId;
  final String? countyId;
  final String? townId;
  final String? q;
  final bool? verified;
  final double? minRating;
  final String? availabilityType;

  const ProfessionalSearchFilters({
    this.categoryId,
    this.specializationId,
    this.countyId,
    this.townId,
    this.q,
    this.verified,
    this.minRating,
    this.availabilityType,
  });

  Map<String, dynamic> toQuery({required int page, required int pageSize}) => {
        if (categoryId != null) 'categoryId': categoryId,
        if (specializationId != null) 'specializationId': specializationId,
        if (countyId != null) 'countyId': countyId,
        if (townId != null) 'townId': townId,
        if (q != null && q!.isNotEmpty) 'q': q,
        if (verified == true) 'verified': 'true',
        if (minRating != null) 'minRating': minRating,
        if (availabilityType != null) 'availabilityType': availabilityType,
        'page': page,
        'pageSize': pageSize,
      };

  @override
  bool operator ==(Object other) =>
      other is ProfessionalSearchFilters &&
      other.categoryId == categoryId &&
      other.specializationId == specializationId &&
      other.countyId == countyId &&
      other.townId == townId &&
      other.q == q &&
      other.verified == verified &&
      other.minRating == minRating &&
      other.availabilityType == availabilityType;

  @override
  int get hashCode => Object.hash(categoryId, specializationId, countyId, townId, q, verified, minRating, availabilityType);
}
