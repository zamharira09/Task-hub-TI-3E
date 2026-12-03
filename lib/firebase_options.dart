// Konfigurasi Firebase untuk TaskHub TI-3E via `--dart-define` / `dart_defines.json`.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static const String _envApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _envWebApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
  );
  static const String _envAndroidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );

  static const String _envAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _envWebAppId = String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
  );
  static const String _envAndroidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );

  static const String _envMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String _envProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String _envAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );
  static const String _envStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String _envMeasurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  static String _firstNonEmpty(String primary, String fallback) {
    final trimmedPrimary = primary.trim();
    return trimmedPrimary.isNotEmpty ? trimmedPrimary : fallback.trim();
  }

  static String _requireDefined(String value, String keyName) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw StateError(
        'Konfigurasi Firebase ($keyName) belum disetel. '
        'Jalankan aplikasi dengan --dart-define-from-file=dart_defines.json.',
      );
    }
    return trimmed;
  }

  static String? _optionalDefined(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static FirebaseOptions _buildOptions({required bool isWeb}) {
    final apiKey = _requireDefined(
      _firstNonEmpty(isWeb ? _envWebApiKey : _envAndroidApiKey, _envApiKey),
      isWeb ? 'FIREBASE_WEB_API_KEY / FIREBASE_API_KEY' : 'FIREBASE_API_KEY',
    );
    final appId = _requireDefined(
      _firstNonEmpty(isWeb ? _envWebAppId : _envAndroidAppId, _envAppId),
      isWeb ? 'FIREBASE_WEB_APP_ID / FIREBASE_APP_ID' : 'FIREBASE_APP_ID',
    );

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: _requireDefined(
        _envMessagingSenderId,
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      projectId: _requireDefined(_envProjectId, 'FIREBASE_PROJECT_ID'),
      authDomain: isWeb ? _optionalDefined(_envAuthDomain) : null,
      storageBucket: _optionalDefined(_envStorageBucket),
      measurementId: isWeb ? _optionalDefined(_envMeasurementId) : null,
    );
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static FirebaseOptions get web => _buildOptions(isWeb: true);

  static FirebaseOptions get android => _buildOptions(isWeb: false);
}
