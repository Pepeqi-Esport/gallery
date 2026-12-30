import 'dart:convert';

/// Update information published in Firebase Remote Config (key: `gallery`).
///
/// Example of the JSON stored in Remote Config:
/// ```json
/// {
///   "version": "1.0.1",
///   "windows_x64_installer": "",
///   "windows_x64_portable": "",
///   "windows_arm64_installer": "",
///   "windows_arm64_portable": "",
///   "android_apk": "https://example.com/gallery-1.0.1.apk",
///   "ios_ipa": ""
/// }
/// ```
class AppUpdateModel {
  final String latestVersion;
  final String androidApkUrl;
  final String iosIpaUrl;

  const new({
    required this.latestVersion,
    required this.androidApkUrl,
    required this.iosIpaUrl,
  });

  /// Returns `null` when [rawValue] is empty or is not a valid update JSON.
  static AppUpdateModel? fromRawValue(String rawValue) {
    final text = rawValue.trim();
    if (text.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final version = _readString(decoded, 'version');
      if (version.isEmpty) {
        return null;
      }

      return AppUpdateModel(
        latestVersion: version,
        androidApkUrl: _readString(decoded, 'android_apk'),
        iosIpaUrl: _readString(decoded, 'ios_ipa'),
      );
    } catch (_) {
      return null;
    }
  }

  static String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return '';
    }
    return value.toString().trim();
  }
}
