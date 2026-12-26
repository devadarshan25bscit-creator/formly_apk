import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/firebase_bootstrap.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/auth_user_entity.dart';

/// Result returned by authentication operations.
class AuthResult {
  const AuthResult.success()
      : isSuccess = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage) : isSuccess = false;

  final bool isSuccess;
  final String? errorMessage;
}

/// Authentication controller supporting **Firebase Authentication** when configured,
/// with a seamless offline [SharedPreferences] fallback before setup or in tests.
class AuthController extends ChangeNotifier {
  AuthController({this._prefs, this._firebaseAuth});

  final SharedPreferences? _prefs;
  final FirebaseAuth? _firebaseAuth;
  AuthUserEntity? _currentUser;

  AuthUserEntity? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? false;
  bool get usingFirebase => FirebaseBootstrap.isInitialized;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    if (usingFirebase) {
      final fbUser = _auth.currentUser;
      if (fbUser != null) {
        _currentUser = _mapFirebaseUser(fbUser);
        notifyListeners();
        return;
      }
    }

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

  /// Registers a new user account via Firebase Auth or local fallback.
  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (usingFirebase) {
      try {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        await credential.user?.updateDisplayName(fullName.trim());
        await credential.user?.reload();
        final refreshed = _auth.currentUser ?? credential.user;
        if (refreshed != null) {
          await _persistSession(_mapFirebaseUser(refreshed, fallbackName: fullName));
        }
        return const AuthResult.success();
      } on FirebaseAuthException catch (e) {
        return AuthResult.failure(_friendlyFirebaseError(e));
      } catch (_) {
        return const AuthResult.failure('Could not create account. Please try again.');
      }
    }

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

  /// Signs in via Firebase Auth or local fallback.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (usingFirebase) {
      try {
        final credential = await _auth.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        if (credential.user != null) {
          await _persistSession(_mapFirebaseUser(credential.user!));
        }
        return const AuthResult.success();
      } on FirebaseAuthException catch (e) {
        return AuthResult.failure(_friendlyFirebaseError(e));
      } catch (_) {
        return const AuthResult.failure('Sign-in failed. Please try again.');
      }
    }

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

  /// Sends a password reset email via Firebase Auth or confirms offline mode.
  Future<AuthResult> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      return const AuthResult.failure('Enter your registered email address.');
    }

    if (usingFirebase) {
      try {
        await _auth.sendPasswordResetEmail(email: normalizedEmail);
        return const AuthResult.success();
      } on FirebaseAuthException catch (e) {
        return AuthResult.failure(_friendlyFirebaseError(e));
      } catch (_) {
        return const AuthResult.failure('Could not send reset email right now.');
      }
    }

    return const AuthResult.success();
  }

  /// Starts a guest session using Firebase Anonymous Auth when active, or locally.
  Future<void> continueAsGuest({String displayName = 'Guest'}) async {
    final cleanedName =
        displayName.trim().isEmpty ? 'Guest' : displayName.trim();

    if (usingFirebase) {
      try {
        final credential = await _auth.signInAnonymously();
        if (credential.user != null) {
          await credential.user!.updateDisplayName(cleanedName);
          await _persistSession(
            _mapFirebaseUser(credential.user!, fallbackName: cleanedName),
          );
          return;
        }
      } catch (_) {
        // Fall through cleanly to offline guest session.
      }
    }

    final guestUser = AuthUserEntity(
      id: 'guest_${DateTime.now().microsecondsSinceEpoch}',
      fullName: cleanedName,
      email: 'guest@local.formly',
      isGuest: true,
      createdAt: DateTime.now(),
    );
    await _persistSession(guestUser);
  }

  /// Signs out from Firebase Auth (if active) and clears local session.
  Future<void> signOut() async {
    if (usingFirebase) {
      try {
        await _auth.signOut();
      } catch (_) {
        // Ignore network errors while clearing local session.
      }
    }
    _currentUser = null;
    final prefs = await _instance;
    await prefs.remove(AppConstants.authSessionStorageKey);
    notifyListeners();
  }

  AuthUserEntity _mapFirebaseUser(User user, {String? fallbackName}) {
    final resolvedName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (fallbackName?.trim().isNotEmpty ?? false)
            ? fallbackName!.trim()
            : (user.isAnonymous ? 'Guest' : (user.email ?? 'User').split('@').first);

    return AuthUserEntity(
      id: user.uid,
      fullName: resolvedName,
      email: user.isAnonymous
          ? 'guest@local.formly'
          : (user.email ?? ''),
      isGuest: user.isAnonymous,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  String _friendlyFirebaseError(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'An account with this email already exists.',
      'invalid-email' => 'Please enter a valid email address.',
      'weak-password' => 'Choose a stronger password (at least 8 characters).',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password. Please try again.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'network-request-failed' => 'No internet connection. Try again later.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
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

  String _encodeToken(String email, String password) {
    final bytes = utf8.encode('formly::$email::$password');
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return base64Url.encode(
      utf8.encode('${hash.toRadixString(16)}:${bytes.length}'),
    );
  }
}
