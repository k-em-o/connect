import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

enum AuthStatus { loading, signedOut, needsPasswordChange, signedIn }

class AuthProfile {
  const AuthProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    required this.isActive,
    required this.mustChangePassword,
    this.studentNumber,
  });

  factory AuthProfile.fromRow(Map<String, dynamic> r) => AuthProfile(
    id: r['id'] as String,
    fullName: r['full_name'] as String? ?? '',
    username: r['username'] as String? ?? '',
    role: r['role'] as String? ?? 'student',
    isActive: r['is_active'] as bool? ?? true,
    mustChangePassword: r['must_change_password'] as bool? ?? false,
    studentNumber: r['student_number'] as String?,
  );

  final String id;
  final String fullName;
  final String username;
  final String role;
  final bool isActive;
  final bool mustChangePassword;
  final String? studentNumber;

  AuthProfile copyWith({String? fullName}) => AuthProfile(
    id: id,
    fullName: fullName ?? this.fullName,
    username: username,
    role: role,
    isActive: isActive,
    mustChangePassword: mustChangePassword,
    studentNumber: studentNumber,
  );

  bool get isAdmin => role == 'admin';
  bool get isTaker => role == 'taker';
  bool get isStudent => role == 'student';
}

class AuthService extends ChangeNotifier {
  AuthStatus _status = AuthStatus.loading;
  AuthProfile? _profile;
  String? _error;
  StreamSubscription<AuthState>? _sub;

  SupabaseClient get _db => Supabase.instance.client;

  AuthStatus get status => _status;
  AuthProfile? get profile => _profile;
  String? get error => _error;

  bool get isAdmin => _profile?.isAdmin ?? false;
  bool get isTaker => _profile?.isTaker ?? false;
  bool get isStudent => _profile?.isStudent ?? false;

  /// `'admin' | 'taker' | 'student'`, or null while signed out.
  String? get role => _profile?.role;

  /// Re-reads the profile row (used after the user edits their own profile).
  Future<void> refreshProfile() async {
    final id = _db.auth.currentUser?.id;
    if (id == null) return;
    await _loadProfile(id);
  }

  /// Applies a server-returned name to the cached profile without another
  /// request. The admin self-edit RPC already persisted it; a refresh here
  /// could sign the admin out on a transient network failure.
  void updateCachedFullName(String fullName) {
    final current = _profile;
    if (current == null) return;
    _profile = current.copyWith(fullName: fullName.trim());
    notifyListeners();
  }

  String? accessToken() => _db.auth.currentSession?.accessToken;

  Future<void> start() async {
    _status = AuthStatus.loading;
    notifyListeners();
    _sub ??= _db.auth.onAuthStateChange.listen(_onAuthState);
    final session = _db.auth.currentSession;
    if (session == null) {
      _set(AuthStatus.signedOut);
    } else {
      await _loadProfile(session.user.id);
    }
  }

  Future<void> _onAuthState(AuthState state) async {
    final session = state.session;
    if (session == null) {
      _profile = null;
      _set(AuthStatus.signedOut);
    } else {
      await _loadProfile(session.user.id);
    }
  }

  void _set(AuthStatus s) {
    _status = s;
    notifyListeners();
  }

  Future<void> _loadProfile(String userId) async {
    try {
      final res = await _db
          .from('profiles')
          .select(
            'id, full_name, username, role, is_active, must_change_password, '
            'student_number',
          )
          .eq('id', userId)
          .single();
      final profile = AuthProfile.fromRow(res);

      if (!profile.isActive) {
        _profile = profile;
        _error = 'account_disabled';
        await _db.auth.signOut();
        _profile = null;
        _set(AuthStatus.signedOut);
        return;
      }

      _profile = profile;
      _error = null;
      _set(
        profile.mustChangePassword
            ? AuthStatus.needsPasswordChange
            : AuthStatus.signedIn,
      );
    } catch (_) {
      _profile = null;
      _error = 'profile_unavailable';
      await _db.auth.signOut();
      _set(AuthStatus.signedOut);
    }
  }

  Future<bool> signIn(String identifier, String password) async {
    _error = null;
    final username = identifier.trim().toLowerCase();
    if (username.isEmpty || password.isEmpty) {
      _error = 'empty_credentials';
      notifyListeners();
      return false;
    }

    try {
      final res = await _db.auth.signInWithPassword(
        email: SupabaseConfig.emailFor(username),
        password: password,
      );
      if (res.session == null) {
        _error = 'invalid_credentials';
        notifyListeners();
        return false;
      }
      await _loadProfile(res.session!.user.id);
      return _status != AuthStatus.signedOut;
    } catch (_) {
      _error = 'invalid_credentials';
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(String newPassword) async {
    _error = null;
    try {
      final res = await _db.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      if (res.user == null) {
        _error = 'update_failed';
        notifyListeners();
        return false;
      }
      await _db.rpc('complete_password_change');
      await _loadProfile(res.user!.id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _profile = null;
    _error = null;
    await _db.auth.signOut();
    _set(AuthStatus.signedOut);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
