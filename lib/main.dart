import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/config/ambiente.dart';
import 'package:grimorio/app/log/app_log.dart';
import 'package:grimorio/app/providers/app_providers.dart';
import 'package:grimorio/app/router/app_router.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/app/theme/app_theme.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/controller/settings/usuario_provider.dart';
import 'package:grimorio/service/api/api_client.dart';
import 'package:grimorio/service/local/ultimo_login_service.dart';
import 'package:grimorio/service/supabase/auth_service.dart';
import 'package:grimorio/service/supabase/perfil_service.dart';
import 'package:grimorio/service/supabase/servicos_banco.dart';
import 'package:grimorio/widgets/erro_widget_card.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurarErros();
  await iniciarSupabase();
  runApp(const GrimorioApp());
}

Future<void> iniciarSupabase() async {
  if (!Ambiente.configurado) {
    AppLog.erro(
      TagLog.app,
      'env.json sem SUPABASE_URL/SUPABASE_ANON_KEY. '
      'rode com --dart-define-from-file=env.json',
    );
    return;
  }
  await Supabase.initialize(
    url: Ambiente.supabaseUrl,
    publishableKey: Ambiente.supabaseAnonKey,
  );
}

void configurarErros() {
  FlutterError.onError = (details) {
    AppLog.erro(
      TagLog.flutter,
      details.exceptionAsString(),
      erro: details.exception,
      stack: details.stack,
    );
    if (kDebugMode) FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (erro, stack) {
    AppLog.erro(TagLog.app, 'erro fora do flutter', erro: erro, stack: stack);
    return true;
  };

  if (kReleaseMode) ErrorWidget.builder = (_) => const ErroWidgetCard();
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({
    super.key,
    this.inicial = Rotas.inicio,
    this.api,
    this.auth,
    this.perfis,
    this.banco,
    this.ultimoLogin,
    this.mostrarApple,
  });

  final String inicial;
  final ApiClient? api;
  final AuthService? auth;
  final PerfilService? perfis;
  final ServicosBanco? banco;
  final UltimoLoginService? ultimoLogin;

  // testes ligam o botao da apple sem o env.json
  final bool? mostrarApple;

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      api: api,
      auth: auth,
      perfis: perfis,
      banco: banco,
      ultimoLogin: ultimoLogin,
      child: _AppComRotas(inicial: inicial, mostrarApple: mostrarApple),
    );
  }
}

class _AppComRotas extends StatefulWidget {
  const _AppComRotas({required this.inicial, this.mostrarApple});

  final String inicial;
  final bool? mostrarApple;

  @override
  State<_AppComRotas> createState() => _AppComRotasState();
}

class _AppComRotasState extends State<_AppComRotas> {
  late final GoRouter appRouter = criarAppRouter(
    auth: context.read<AuthProvider>(),
    usuario: context.read<UsuarioProvider>(),
    inicial: widget.inicial,
    mostrarApple: widget.mostrarApple,
  );

  @override
  void dispose() {
    appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Grimório RPG',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
