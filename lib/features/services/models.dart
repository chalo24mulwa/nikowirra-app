/// Mirrors the website's 4-level services taxonomy (MainCategory ->
/// Subcategory -> Profession -> Specialization), as returned by
/// GET /api/categories/tree -> { mainCategories: [...] } (see
/// src/app/api/categories/tree/route.ts and getFullTaxonomyTree() in
/// src/lib/directory.ts for the exact Prisma field names mirrored here).
class TaxonomySpecialization {
  final String id;
  final String name;

  const TaxonomySpecialization({required this.id, required this.name});

  factory TaxonomySpecialization.fromJson(Map<String, dynamic> json) =>
      TaxonomySpecialization(id: json['id'] as String, name: json['name'] as String);
}

class TaxonomyProfession {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  final bool requiresVerification;
  final List<TaxonomySpecialization> specializations;

  const TaxonomyProfession({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.requiresVerification = false,
    this.specializations = const [],
  });

  factory TaxonomyProfession.fromJson(Map<String, dynamic> json) => TaxonomyProfession(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        icon: json['icon'] as String?,
        requiresVerification: json['requiresVerification'] as bool? ?? false,
        specializations: (json['specializations'] as List<dynamic>? ?? [])
            .map((s) => TaxonomySpecialization.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class TaxonomySubcategory {
  final String id;
  final String name;
  final String slug;
  final int sortOrder;
  final List<TaxonomyProfession> professions;

  const TaxonomySubcategory({
    required this.id,
    required this.name,
    required this.slug,
    this.sortOrder = 0,
    this.professions = const [],
  });

  factory TaxonomySubcategory.fromJson(Map<String, dynamic> json) => TaxonomySubcategory(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        sortOrder: json['sortOrder'] as int? ?? 0,
        professions: (json['professions'] as List<dynamic>? ?? [])
            .map((p) => TaxonomyProfession.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}

class TaxonomyMainCategory {
  final String id;
  final String code;
  final String name;
  final String slug;
  final String? icon;
  final int sortOrder;
  final List<TaxonomySubcategory> subcategories;

  const TaxonomyMainCategory({
    required this.id,
    required this.code,
    required this.name,
    required this.slug,
    this.icon,
    this.sortOrder = 0,
    this.subcategories = const [],
  });

  factory TaxonomyMainCategory.fromJson(Map<String, dynamic> json) => TaxonomyMainCategory(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        icon: json['icon'] as String?,
        sortOrder: json['sortOrder'] as int? ?? 0,
        subcategories: (json['subcategories'] as List<dynamic>? ?? [])
            .map((s) => TaxonomySubcategory.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}
