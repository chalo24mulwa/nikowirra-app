/// A small reference type (id + name) shared by categories/specializations
/// as they come back nested inside an agency worker's profile.
class AgencyRef {
  final String id;
  final String name;
  const AgencyRef({required this.id, required this.name});

  factory AgencyRef.fromJson(Map<String, dynamic> json) =>
      AgencyRef(id: json['id'] as String, name: json['name'] as String);
}

/// A worker roster entry owned by an agency account — a real
/// ProfessionalProfile/User under the hood, but with no login of its own;
/// see GET/POST /api/agency/workers and GET/PUT /api/agency/workers/[id].
class AgencyWorker {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? bio;
  final String county;
  final String? town;
  final String? countyId;
  final String? constituencyId;
  final String? townId;
  final int? experienceYears;
  final String? availabilityType;
  final bool isOnline;
  final bool verified;
  final List<AgencyRef> categories;
  final List<AgencyRef> specializations;
  final DateTime? createdAt;

  const AgencyWorker({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.bio,
    required this.county,
    this.town,
    this.countyId,
    this.constituencyId,
    this.townId,
    this.experienceYears,
    this.availabilityType,
    this.isOnline = false,
    this.verified = false,
    this.categories = const [],
    this.specializations = const [],
    this.createdAt,
  });

  /// Handles both shapes the backend returns: the full profile (with
  /// `user`/`categories`/`specializations` included, from GET/PUT) and the
  /// bare `professionalProfile.create()` result (from POST, no includes).
  factory AgencyWorker.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return AgencyWorker(
      id: json['id'] as String,
      name: user?['name'] as String? ?? '',
      email: user?['email'] as String? ?? '',
      phone: user?['phone'] as String?,
      bio: json['bio'] as String?,
      county: json['county'] as String? ?? '',
      town: json['town'] as String?,
      countyId: json['countyId'] as String?,
      constituencyId: json['constituencyId'] as String?,
      townId: json['townId'] as String?,
      experienceYears: json['experienceYears'] as int?,
      availabilityType: json['availabilityType'] as String?,
      isOnline: json['isOnline'] as bool? ?? false,
      verified: json['verified'] as bool? ?? false,
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((c) => AgencyRef.fromJson((c as Map<String, dynamic>)['category'] as Map<String, dynamic>))
          .toList(),
      specializations: (json['specializations'] as List<dynamic>? ?? [])
          .map((s) => AgencyRef.fromJson((s as Map<String, dynamic>)['specialization'] as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
    );
  }
}

/// -- Category tree (MainCategory -> Subcategory -> Profession ->
/// Specialization), from GET /api/categories/tree. `categoryIds` on a
/// worker refer to the Profession level (`CategoryProfession.id`).

class CategorySpecialization {
  final String id;
  final String name;
  const CategorySpecialization({required this.id, required this.name});

  factory CategorySpecialization.fromJson(Map<String, dynamic> json) =>
      CategorySpecialization(id: json['id'] as String, name: json['name'] as String);
}

class CategoryProfession {
  final String id;
  final String name;
  final List<CategorySpecialization> specializations;
  const CategoryProfession({required this.id, required this.name, this.specializations = const []});

  factory CategoryProfession.fromJson(Map<String, dynamic> json) => CategoryProfession(
        id: json['id'] as String,
        name: json['name'] as String,
        specializations: (json['specializations'] as List<dynamic>? ?? [])
            .map((s) => CategorySpecialization.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class CategorySubcategory {
  final String id;
  final String name;
  final List<CategoryProfession> professions;
  const CategorySubcategory({required this.id, required this.name, this.professions = const []});

  factory CategorySubcategory.fromJson(Map<String, dynamic> json) => CategorySubcategory(
        id: json['id'] as String,
        name: json['name'] as String,
        professions: (json['professions'] as List<dynamic>? ?? [])
            .map((p) => CategoryProfession.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}

class CategoryMainCategory {
  final String id;
  final String name;
  final List<CategorySubcategory> subcategories;
  const CategoryMainCategory({required this.id, required this.name, this.subcategories = const []});

  factory CategoryMainCategory.fromJson(Map<String, dynamic> json) => CategoryMainCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        subcategories: (json['subcategories'] as List<dynamic>? ?? [])
            .map((s) => CategorySubcategory.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

/// -- Location tree (County -> Constituency -> Town), from
/// GET /api/locations/tree.

class LocationTown {
  final String id;
  final String name;
  const LocationTown({required this.id, required this.name});

  factory LocationTown.fromJson(Map<String, dynamic> json) =>
      LocationTown(id: json['id'] as String, name: json['name'] as String);
}

class LocationConstituency {
  final String id;
  final String name;
  final List<LocationTown> towns;
  const LocationConstituency({required this.id, required this.name, this.towns = const []});

  factory LocationConstituency.fromJson(Map<String, dynamic> json) => LocationConstituency(
        id: json['id'] as String,
        name: json['name'] as String,
        towns: (json['towns'] as List<dynamic>? ?? []).map((t) => LocationTown.fromJson(t as Map<String, dynamic>)).toList(),
      );
}

class LocationCounty {
  final String id;
  final String name;
  final List<LocationConstituency> constituencies;
  const LocationCounty({required this.id, required this.name, this.constituencies = const []});

  factory LocationCounty.fromJson(Map<String, dynamic> json) => LocationCounty(
        id: json['id'] as String,
        name: json['name'] as String,
        constituencies: (json['constituencies'] as List<dynamic>? ?? [])
            .map((c) => LocationConstituency.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
}

/// Company details for a COMPANY-kind account (agency or business customer)
/// — GET/PUT /api/company-profile.
class CompanyProfile {
  final String companyName;
  final String? registrationNumber;
  final String? industry;
  final bool verified;

  const CompanyProfile({
    required this.companyName,
    this.registrationNumber,
    this.industry,
    this.verified = false,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) => CompanyProfile(
        companyName: json['companyName'] as String? ?? '',
        registrationNumber: json['registrationNumber'] as String?,
        industry: json['industry'] as String?,
        verified: json['verified'] as bool? ?? false,
      );
}
