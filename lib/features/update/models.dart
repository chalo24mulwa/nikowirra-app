class AvailableUpdate {
  final String version;
  final int buildNumber;
  final String? releaseNotes;
  final String downloadUrl;

  AvailableUpdate({
    required this.version,
    required this.buildNumber,
    required this.releaseNotes,
    required this.downloadUrl,
  });

  factory AvailableUpdate.fromJson(Map<String, dynamic> json) => AvailableUpdate(
        version: json['version'] as String,
        buildNumber: json['buildNumber'] as int,
        releaseNotes: json['releaseNotes'] as String?,
        downloadUrl: json['downloadUrl'] as String,
      );
}
