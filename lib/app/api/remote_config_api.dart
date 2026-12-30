import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gallery/config/env_config.dart';
import 'package:http/http.dart' as http;

/// Reads values from Firebase Remote Config using the public REST endpoint,
/// so no native Firebase setup (google-services.json) is needed.
class RemoteConfigApi {
  static const Duration _timeout = Duration(seconds: 15);

  /// Returns the value of [key], or `null` if the key does not exist.
  /// Throws an [Exception] when the request fails.
  static Future<String?> fetchValue(String key) async {
    await EnvConfig.ensureLoaded();

    final projectNumber = EnvConfig.firebaseProjectNumber;
    final appId = EnvConfig.firebaseAppId;
    final apiKey = EnvConfig.firebaseApiKey;
    if (projectNumber.isEmpty || appId.isEmpty || apiKey.isEmpty) {
      throw Exception('Firebase configuration is missing in .env');
    }

    final url = Uri.parse('https://firebaseremoteconfig.googleapis.com/v1/projects/$projectNumber/namespaces/firebase:fetch');
    final body = jsonEncode({
      'appId': appId,
      // Remote Config only needs a stable id for this client.
      'appInstanceId': 'gallery-update-checker',
      'sdkVersion': '1.0.0',
      'languageCode': 'en',
    });

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: body,
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      debugPrint('Remote Config fetch failed: ${response.statusCode} ${response.body}');
      throw Exception('Remote Config request failed (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    final entries = decoded['entries'];
    if (entries is! Map<String, dynamic>) {
      return null;
    }
    final value = entries[key];
    if (value == null) {
      return null;
    }
    return value.toString();
  }
}
