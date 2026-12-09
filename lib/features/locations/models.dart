/// Mirrors the website's locations directory (County -> Constituency ->
/// Town), as returned by GET /api/locations/tree -> { counties: [...] }
/// (see src/app/api/locations/tree/route.ts and getFullLocationTree() in
/// src/lib/directory.ts). The website's own /locations/[county] page flattens
/// constituencies and lists a county's towns directly (see
/// src/app/locations/[county]/page.tsx), so [LocationCounty.fromJson] does
/// the same flattening here rather than exposing a separate constituency
/// drill-down level.
class LocationTown {
  final String id;
  final String name;
  final String slug;

  const LocationTown({required this.id, required this.name, required this.slug});

  factory LocationTown.fromJson(Map<String, dynamic> json) =>
      LocationTown(id: json['id'] as String, name: json['name'] as String, slug: json['slug'] as String);
}

class LocationCounty {
  final String id;
  final String name;
  final String slug;
  final List<LocationTown> towns;

  const LocationCounty({required this.id, required this.name, required this.slug, this.towns = const []});

  factory LocationCounty.fromJson(Map<String, dynamic> json) {
    final constituencies = json['constituencies'] as List<dynamic>? ?? [];
    final towns = constituencies
        .expand((c) => (c as Map<String, dynamic>)['towns'] as List<dynamic>? ?? [])
        .map((t) => LocationTown.fromJson(t as Map<String, dynamic>))
        .toList();
    return LocationCounty(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      towns: towns,
    );
  }
}
