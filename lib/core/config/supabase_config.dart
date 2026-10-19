abstract final class SupabaseConfig {
  static const url = 'https://zvlmutdcfdtfxxjiufpj.supabase.co';

  static const publishableKey =
      'sb_publishable_KAp5qlX0eKXRLdlemzKCfg_WiIQOjVd';

  static const emailDomain = 'connect.com';

  static const adminUsersFn = 'super-task';

  static String emailFor(String username) => '$username@$emailDomain';
}
