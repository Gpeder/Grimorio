// chaves vindas do --dart-define-from-file=env.json
abstract final class Ambiente {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  // deep link de volta do login com apple e google
  static const redirectAuth = String.fromEnvironment('SUPABASE_REDIRECT');
  static bool get configurado =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // clientes oauth do google cloud
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static bool get googleConfigurado => googleWebClientId.isNotEmpty;
}
