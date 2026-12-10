import '../search/models.dart';

/// Mirrors GET /api/saved-professionals's response shape (`{ saved }`),
/// where each entry is a SavedProfessional record with its `professional`
/// relation included (user.name + categories). The nested professional is
/// reshaped into a [ProfessionalSearchResult] so it can be rendered with
/// the existing [ProfessionalResultTile] used by the search/locations
/// screens, instead of a second near-duplicate card widget.
class SavedProfessional {
  final String id;
  final String professionalId;
  final DateTime createdAt;
  final ProfessionalSearchResult professional;

  const SavedProfessional({
    required this.id,
    required this.professionalId,
    required this.createdAt,
    required this.professional,
  });

  factory SavedProfessional.fromJson(Map<String, dynamic> json) {
    final p = json['professional'] as Map<String, dynamic>;
    final categories = (p['categories'] as List<dynamic>? ?? [])
        .map((c) => ((c as Map<String, dynamic>)['category'] as Map<String, dynamic>?)?['name'] as String?)
        .whereType<String>()
        .toList();
    return SavedProfessional(
      id: json['id'] as String,
      professionalId: json['professionalId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      professional: ProfessionalSearchResult(
        id: p['id'] as String,
        name: (p['user'] as Map<String, dynamic>?)?['name'] as String? ?? 'Professional',
        bio: p['bio'] as String?,
        county: p['county'] as String,
        town: p['town'] as String?,
        isOnline: p['isOnline'] as bool? ?? false,
        verified: p['verified'] as bool? ?? false,
        ratingAvg: (p['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: p['ratingCount'] as int? ?? 0,
        categories: categories,
      ),
    );
  }
}
