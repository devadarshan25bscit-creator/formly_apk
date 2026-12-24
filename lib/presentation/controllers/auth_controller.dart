import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/auth_user_entity.dart';

/// Result returned by local authentication operations.
class AuthResult {
  const AuthResult.success()
      : isSuccess = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage) : isSuccess = false;

  final bool isSuccess;
  final String? errorMessage;
}

/// Offline-first local authentication controller backed by [SharedPreferences].
class AuthController extends ChangeNotifier {
  AuthController({this._prefs});

  final SharedPreferences? _prefs;
  AuthUserEntity? _currentUser;

  AuthUserEntity? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? false;

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.authSessionStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      _currentUser = null;
      notifyListeners();
      return;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _currentUser = AuthUserEntity.fromJson(decoded);
    } catch (_) {
      _currentUser = null;
    }
    notifyListeners();
  }

  /// Registers a new local user account and signs them in immediately.
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();

    if (users.containsKey(normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists. Try logging in.',
      );
    }

    final user = AuthUserEntity(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      isGuest: false,
      createdAt: DateTime.now(),
    );

    users[normalizedEmail] = {
      ...user.toJson(),
      'passwordToken': _encodeToken(normalizedEmail, password),
    };
    await _saveUsers(users);
    await _persistSession(user);
    return const AuthResult.success();
  }

  /// Signs in an existing locally registered account.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();
    final record = users[normalizedEmail];

    if (record == null) {
      return const AuthResult.failure(
        'No account found for this email. Create one or continue as guest.',
      );
    }

    final expected = record['passwordToken'] as String?;
    final provided = _encodeToken(normalizedEmail, password);
    if (expected != provided) {
      return const AuthResult.failure('Incorrect password. Please try again.');
    }

    final user = AuthUserEntity.fromJson(record);
    await _persistSession(user);
    return const AuthResult.success();
  }

  /// Simulates sending a password reset link for an email address.
  Future<AuthResult> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      return const AuthResult.failure('Enter your registered email address.');
    }
    return const AuthResult.success();
  }

  /// Starts a local guest session with no account required.
  Future<void> continueAsGuest({String displayName = 'Guest'}) async {
    final cleanedName =
        displayName.trim().isEmpty ? 'Guest' : displayName.trim();
    final guestUser = AuthUserEntity(
      id: 'guest_${DateTime.now().microsecondsSinceEpoch}',
      fullName: cleanedName,
      email: 'guest@local.formly',
      isGuest: true,
      createdAt: DateTime.now(),
    );
    await _persistSession(guestUser);
  }

  /// Clears the active user or guest session while keeping saved accounts.
  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await _instance;
    await prefs.remove(AppConstants.authSessionStorageKey);
    notifyListeners();
  }

  Future<void> _persistSession(AuthUserEntity user) async {
    _currentUser = user;
    final prefs = await _instance;
    await prefs.setString(
      AppConstants.authSessionStorageKey,
      jsonEncode(user.toJson()),
    );
    notifyListeners();
  }

  Future<Map<String, Map<String, dynamic>>> _readUsers() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.authUsersStorageKey);
    if (raw == null || raw.trim().isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveUsers(Map<String, Map<String, dynamic>> users) async {
    final prefs = await _instance;
    await prefs.setString(
      AppConstants.authUsersStorageKey,
      jsonEncode(users),
    );
  }

  /// Lightweight salted encoding for offline-only demo authentication.
  String _encodeToken(String email, String password) {
    final bytes = utf8.encode('formly::$email::$password');
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return base64Url.encode(utf8.encode('${hash.toRadixString(16)}:${bytes.length}'));
  }
}
