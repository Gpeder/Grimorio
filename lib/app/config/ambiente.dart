// chaves vindas do --dart-define-from-file=env.json
abstract final class Ambiente {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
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

  // so liga com conta apple developer paga
  static const appleLigado = bool.fromEnvironment('APPLE_LIGADO');
}
