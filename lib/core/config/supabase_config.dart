import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class SupabaseConfig {
  static final url = dotenv.env['SUPABASE_URL']!;

  static final publishableKey = dotenv.env['API_KAY']!;

  static final emailDomain = dotenv.env['APP_DOMAIN']!;

  static final adminUsersFn = dotenv.env['ADMIN_USERS_FN']!;

  static String emailFor(String username) => '$username@$emailDomain';
}
