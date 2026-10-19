import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';

class AdminApiException implements Exception {
  const AdminApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class CreatedAccount {
  const CreatedAccount({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    required this.password,
  });

  final String id;
  final String fullName;
  final String username;
  final String role;
  final String password;
}

/// A row of `public.profiles` as shown in the admin accounts list.
class Account {
  const Account({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    required this.isActive,
    required this.mustChangePassword,
    this.studentNumber,
  });

  factory Account.fromRow(Map<String, dynamic> r) => Account(
    id: r['id'] as String? ?? '',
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
}

abstract final class AdminUsersApi {
  static SupabaseClient get _db => Supabase.instance.client;

  /// Every account (admins, takers, students). RLS lets an active admin
  /// select all rows of `profiles`.
  static Future<List<Account>> list() async {
    try {
      final rows = await _db
          .from('profiles')
          .select(
            'id, full_name, username, role, is_active, student_number, '
            'must_change_password',
          )
          .order('role')
          .order('full_name');
      return rows
          .whereType<Map<String, dynamic>>()
          .map(Account.fromRow)
          .toList();
    } on PostgrestException catch (e) {
      throw AdminApiException(e.message);
    }
  }

  /// Renames an account and/or changes its role via `admin_update_user`.
  static Future<void> update({
    required String userId,
    required String fullName,
    required String role,
    String? studentNumber,
  }) async {
    try {
      await _db.rpc(
        'admin_update_user',
        params: {
          'p_user_id': userId,
          'p_full_name': fullName.trim(),
          'p_role': role,
          'p_student_number': (studentNumber ?? '').trim().isEmpty
              ? null
              : studentNumber!.trim(),
        },
      );
    } on PostgrestException catch (e) {
      throw AdminApiException(_rpcMessage(e.message));
    }
  }

  /// Enables / disables sign-in for an account (Edge Function).
  static Future<void> setActive(String userId, bool active) async {
    await _invoke({
      'action': 'set_active',
      'user_id': userId,
      'active': active,
    });
  }

  /// Generates a new password and forces a change on next sign-in.
  static Future<String> resetPassword(String userId) async {
    final data = await _invoke({'action': 'reset_password', 'user_id': userId});
    return data['password'] as String? ?? '';
  }

  static Future<CreatedAccount> create({
    required String fullName,
    required String role,
    String? username,
    String? studentNumber,
    String? password,
  }) async {
    final body = <String, dynamic>{
      'action': 'create',
      'full_name': fullName.trim(),
      'role': role,
      if (username != null && username.trim().isNotEmpty)
        'username': username.trim().toLowerCase(),
      if (studentNumber != null && studentNumber.trim().isNotEmpty)
        'student_number': studentNumber.trim(),
      if (password != null && password.isNotEmpty) 'password': password,
    };

    final data = await _invoke(body);
    final user = data['user'] as Map<String, dynamic>;
    return CreatedAccount(
      id: user['id'] as String? ?? '',
      fullName: user['full_name'] as String? ?? '',
      username: user['username'] as String? ?? '',
      role: user['role'] as String? ?? role,
      password: user['password'] as String? ?? '',
    );
  }

  /// Invokes the `admin-users` Edge Function and normalises its errors.
  static Future<Map<String, dynamic>> _invoke(Map<String, dynamic> body) async {
    try {
      final res = await _db.functions.invoke(
        SupabaseConfig.adminUsersFn,
        body: body,
      );
      final data = res.data;
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    } on FunctionException catch (e) {
      throw AdminApiException(_extractMessage(e.details));
    } catch (e) {
      throw AdminApiException(e.toString());
    }
  }

  /// Turns the RPC's raw exception text into something a human can read.
  static String _rpcMessage(String raw) {
    final msg = raw.toLowerCase();
    if (msg.contains('cannot_edit_self')) return 'cannot_edit_self';
    if (msg.contains('student_number_required')) {
      return 'student_number_required';
    }
    if (msg.contains('invalid_role')) return 'invalid_role';
    if (msg.contains('invalid_name')) return 'invalid_name';
    if (msg.contains('user_not_found')) return 'user_not_found';
    if (msg.contains('not allowed')) return 'not_allowed';
    return raw;
  }

  static String _extractMessage(dynamic details) {
    if (details is Map && details['error'] != null) {
      return details['error'].toString();
    }
    if (details is String && details.isNotEmpty) return details;
    return 'unknown_error';
  }
}
