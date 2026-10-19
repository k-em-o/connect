import 'package:supabase_flutter/supabase_flutter.dart';

/// Read/write access to the signed-in user's own profile row.
///
/// `profiles` grants SELECT (but not UPDATE) to `authenticated`, so the name
/// change goes through the SECURITY DEFINER RPC `update_my_profile`.
abstract final class ProfileRepository {
  static SupabaseClient get _db => Supabase.instance.client;

  /// The signed-in user's profile row (id, full_name, username, role, …).
  static Future<Map<String, dynamic>> myProfile() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return const {};
    return await _db
        .from('profiles')
        .select('id, full_name, username, role, is_active, student_number')
        .eq('id', uid)
        .single();
  }

  /// Renames the signed-in user.
  static Future<void> updateMyName(String fullName) async {
    await _db.rpc(
      'update_my_profile',
      params: {'p_full_name': fullName.trim()},
    );
  }
}
