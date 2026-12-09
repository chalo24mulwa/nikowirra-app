import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';
import '../../core/api_client.dart';
import 'models.dart';

/// Checks /api/app-releases/latest (the same public, unauthenticated
/// endpoint the website's /download-app page reads) against this install's
/// own build number. Never throws — a failed check just means no update
/// banner, not a startup crash.
class UpdateService {
  UpdateService._();
  static final instance = UpdateService._();

  Future<AvailableUpdate?> checkForUpdate() async {
    final platform = Platform.isAndroid ? 'ANDROID' : (Platform.isWindows ? 'WINDOWS' : null);
    if (platform == null) return null;

    try {
      final info = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(info.buildNumber) ?? 0;

      final res = await ApiClient.instance.dio.get('/api/app-releases/latest', queryParameters: {'platform': platform});
      final releaseJson = res.data['release'] as Map<String, dynamic>?;
      if (releaseJson == null) return null;

      final update = AvailableUpdate.fromJson(releaseJson);
      if (update.buildNumber <= currentBuild) return null;
      return update;
    } catch (_) {
      return null;
    }
  }
}
