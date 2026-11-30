import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_images.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/controller/grimoire/estado_lista.dart';
import 'package:grimorio/controller/settings/usuario_provider.dart';
import 'package:grimorio/view/auth/components/botao_auth.dart';
import 'package:grimorio/widgets/snack_bar.dart';
import 'package:provider/provider.dart';

// logado esperando o perfil; o router sai daqui sozinho
class CarregandoConta extends StatelessWidget {
  const CarregandoConta({super.key});

  static const _larguraMaxima = 320.0;

  Future<void> _sair(BuildContext context) async {
    try {
      await context.read<AuthProvider>().sair();
    } catch (e, stack) {
      if (context.mounted) mostrarErro(context, e, stack: stack, onde: 'sair');
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<UsuarioProvider>();
    final erro = usuario.carregamento == Carregamento.erro;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _larguraMaxima),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppImages.logo,
                    height: 120,
                    filterQuality: FilterQuality.none,
                    semanticLabel: 'Grimório',
                  ),
                  const SizedBox(height: AppSpacing.large),
                  if (!erro)
                    const CircularProgressIndicator(
                      color: AppColors.secondary,
                      semanticsLabel: 'Carregando sua conta',
                    )
                  else ...[
                    Text(
                      usuario.mensagemErro ?? 'Algo deu errado. Tente de novo.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.large),
                    BotaoAuth(
                      texto: 'Tentar de novo',
                      onPressed: usuario.carregar,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    TextButton(
                      onPressed: () => _sair(context),
                      child: const Text('Sair'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
