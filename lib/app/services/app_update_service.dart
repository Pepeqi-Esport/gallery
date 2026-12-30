import 'package:gallery/app/api/remote_config_api.dart';
import 'package:gallery/app/models/app_update_model.dart';
import 'package:gallery/app/models/device.dart';

enum AppUpdateStatus { upToDate, updateAvailable, failed }

class AppUpdateResult {
  final AppUpdateStatus status;
  final String currentVersion;
  final String latestVersion;
  final String downloadUrl;

  const new({
    required this.status,
    required this.currentVersion,
    required this.latestVersion,
    this.downloadUrl = '',
  });
}

class AppUpdateService {
  /// Name of the Remote Config parameter that holds this app's update info.
  static const String remoteConfigKey = 'gallery';

  static Future<AppUpdateResult> checkForUpdate() async {
    final currentVersion = device.packageVersion;

    try {
      final rawValue = await RemoteConfigApi.fetchValue(remoteConfigKey);
      if (rawValue == null) {
        return AppUpdateResult(
          status: AppUpdateStatus.failed,
          currentVersion: currentVersion,
          latestVersion: '',
        );
      }

      final updateInfo = AppUpdateModel.fromRawValue(rawValue);
      if (updateInfo == null) {
        return AppUpdateResult(
          status: AppUpdateStatus.failed,
          currentVersion: currentVersion,
          latestVersion: '',
        );
      }

      final latestVersion = updateInfo.latestVersion;
      final isNewer = isVersionNewer(latestVersion, currentVersion);
      if (isNewer) {
        return AppUpdateResult(
          status: AppUpdateStatus.updateAvailable,
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          downloadUrl: updateInfo.androidApkUrl,
        );
      }

      return AppUpdateResult(
        status: AppUpdateStatus.upToDate,
        currentVersion: currentVersion,
        latestVersion: latestVersion,
      );
    } catch (_) {
      return AppUpdateResult(
        status: AppUpdateStatus.failed,
        currentVersion: currentVersion,
        latestVersion: '',
      );
    }
  }

  /// Returns `true` when [latest] is higher than [current].
  /// Versions look like `1.2.3` (a `+build` or `-suffix` part is ignored).
  static bool isVersionNewer(String latest, String current) {
    final latestParts = _parseVersion(latest);
    final currentParts = _parseVersion(current);

    final length = latestParts.length > currentParts.length ? latestParts.length : currentParts.length;
    for (var i = 0; i < length; i++) {
      var latestNumber = 0;
      if (i < latestParts.length) {
        latestNumber = latestParts[i];
      }
      var currentNumber = 0;
      if (i < currentParts.length) {
        currentNumber = currentParts[i];
      }

      if (latestNumber > currentNumber) {
        return true;
      }
      if (latestNumber < currentNumber) {
        return false;
      }
    }
    return false;
  }

  static List<int> _parseVersion(String version) {
    var cleaned = version.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }

    final plusIndex = cleaned.indexOf('+');
    if (plusIndex != -1) {
      cleaned = cleaned.substring(0, plusIndex);
    }
    final dashIndex = cleaned.indexOf('-');
    if (dashIndex != -1) {
      cleaned = cleaned.substring(0, dashIndex);
    }

    final numbers = <int>[];
    for (final part in cleaned.split('.')) {
      numbers.add(int.tryParse(part) ?? 0);
    }
    return numbers;
  }
}
