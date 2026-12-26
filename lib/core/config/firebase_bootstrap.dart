import 'package:flutter/foundation.dart';

/// Holds runtime Firebase initialization status so Formly gracefully falls back
/// to offline-first local storage until project credentials are configured.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static String? _statusMessage;

  static bool get isInitialized => _initialized;
  static String get statusMessage =>
      _statusMessage ??
      (_initialized
          ? 'Connected to Firebase Auth & Cloud Firestore'
          : 'Offline local mode — run `flutterfire configure` to enable cloud sync');

  /// Initializes Firebase when platform options are supplied.
  /// Passing `null` keeps the app safely running in offline-first local mode.
  static Future<bool> initialize({
    Future<void> Function()? initializer,
  }) async {
    if (initializer == null) {
      _initialized = false;
      _statusMessage =
          'Offline local mode — Firebase options not configured yet.';
      return false;
    }

    try {
      await initializer();
      _initialized = true;
      _statusMessage = 'Connected to Firebase Auth & Cloud Firestore.';
      return true;
    } catch (error) {
      _initialized = false;
      _statusMessage = 'Firebase unavailable; using offline storage.';
      if (kDebugMode) {
        debugPrint('FirebaseBootstrap fallback: $error');
      }
      return false;
    }
  }

  @visibleForTesting
  static void resetForTesting({bool initialized = false, String? message}) {
    _initialized = initialized;
    _statusMessage = message;
  }
}
