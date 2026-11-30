import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/config/ambiente.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/model/metodo_login.dart';
import 'package:grimorio/service/supabase/auth_erro.dart';
import 'package:grimorio/view/auth/components/login_header.dart';
import 'package:grimorio/view/auth/components/metodo_login_button.dart';
import 'package:grimorio/view/auth/components/termos_footer.dart';
import 'package:grimorio/widgets/snack_bar.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:provider/provider.dart';

// porta de entrada: apple, google ou e-mail
class Login extends StatefulWidget {
  const Login({super.key, this.mostrarApple});

  // so para testes; no app vale o APPLE_LIGADO do env.json
  final bool? mostrarApple;

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  static const _larguraMaxima = 480.0;
  static const _alturaMinimaTopo = 240.0;

  // botao que esta esperando o google ou a apple
  MetodoLogin? _tocado;

  // apple no android volta do navegador
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    auth.carregarUltimoMetodo();
    _ciclo = AppLifecycleListener(onResume: auth.voltouAoApp);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  Future<void> _social(MetodoLogin metodo) async {
    final auth = context.read<AuthProvider>();
    if (auth.carregando) return;
    setState(() => _tocado = metodo);
    try {
      // com a sessao o router leva para o inicio ou o /bem-vindo
      await switch (metodo) {
        MetodoLogin.apple => auth.entrarComApple(),
        _ => auth.entrarComGoogle(),
      };
    } on AuthErro catch (e, stack) {
      if (mounted) {
        mostrarErro(context, e, stack: stack, onde: 'entrar ${metodo.name}');
      }
    } finally {
      if (mounted) setState(() => _tocado = null);
    }
  }

  void _emBreve(String pagina) => mostrarAviso(context, '$pagina em breve.');

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final carregando = auth.carregando;
    final ultimo = auth.ultimoMetodo;
    final apple = widget.mostrarApple ?? Ambiente.appleLigado;
    final baixo = MediaQuery.paddingOf(context).bottom;

    MetodoLoginButton social(
      MetodoLogin metodo,
      String texto,
      IconData icone,
    ) => MetodoLoginButton(
      key: ValueKey('login-${metodo.name}'),
      texto: texto,
      icone: icone,
      ultimoUsado: ultimo == metodo,
      carregando:
          _tocado == metodo ||
          (auth.esperandoNavegador && auth.metodoPendente == metodo),
      onPressed: carregando ? null : () => _social(metodo),
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final topo = (constraints.maxHeight / 2).clamp(
            _alturaMinimaTopo,
            double.infinity,
          );

          return CustomScrollView(
            slivers: [
              // ilustracao e logo
              SliverToBoxAdapter(child: LoginHeader(altura: topo)),
              // metodos e termos
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _larguraMaxima),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.large,
                        AppSpacing.large,
                        AppSpacing.large,
                        AppSpacing.large + baixo,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (apple) ...[
                            social(
                              MetodoLogin.apple,
                              'Continuar com Apple',
                              Pixel.apple,
                            ),
                            const SizedBox(height: AppSpacing.medium),
                          ],
                          social(
                            MetodoLogin.google,
                            'Continuar com Google',
                            Pixel.google,
                          ),
                          const SizedBox(height: AppSpacing.large),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.small,
                            runSpacing: AppSpacing.small,
                            children: [
                              TextButton(
                                onPressed: carregando
                                    ? null
                                    : () => context.pushNamed(
                                        Rotas.nomeEntrarEmail,
                                      ),
                                child: const Text('Continuar com e-mail'),
                              ),
                              if (ultimo == MetodoLogin.email)
                                const SeloUltimoUsado(),
                            ],
                          ),
                          const Spacer(),
                          const SizedBox(height: AppSpacing.large),
                          TermosFooter(
                            onTermos: () => _emBreve('Termos de uso'),
                            onPrivacidade: () =>
                                _emBreve('Política de privacidade'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
