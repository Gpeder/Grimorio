import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/controller/auth/validador_auth.dart';
import 'package:grimorio/controller/settings/usuario_provider.dart';
import 'package:grimorio/view/auth/components/auth_header.dart';
import 'package:grimorio/view/auth/components/auth_layout.dart';
import 'package:grimorio/view/auth/components/botao_auth.dart';
import 'package:grimorio/view/auth/components/campo_auth.dart';
import 'package:grimorio/widgets/appcard.dart';
import 'package:grimorio/widgets/snack_bar.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:provider/provider.dart';

// conta do google/apple sem nome escolhe antes da home
class EscolherNome extends StatefulWidget {
  const EscolherNome({super.key});

  @override
  State<EscolherNome> createState() => _EscolherNomeState();
}

class _EscolherNomeState extends State<EscolherNome> {
  static const _maxNome = 40;

  late final TextEditingController _nome = TextEditingController(
    text: _sugestao(context.read<AuthProvider>().nomeDoProvedor),
  );
  bool _tentou = false;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  static String _sugestao(String? nome) {
    final limpo = nome?.trim() ?? '';
    return limpo.length <= _maxNome
        ? limpo
        : limpo.substring(0, _maxNome).trim();
  }

  String? get _erroNome => _tentou ? ValidadorAuth.nome(_nome.text) : null;

  void _digitou(String _) {
    if (_tentou) setState(() {});
  }

  // com o nome salvo o router leva para o inicio
  Future<void> _continuar() async {
    if (_salvando) return;
    setState(() => _tentou = true);
    if (_erroNome != null) return;

    setState(() => _salvando = true);
    try {
      await context.read<UsuarioProvider>().definirNome(_nome.text);
    } catch (e, stack) {
      if (mounted) mostrarErro(context, e, stack: stack, onde: 'definir nome');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _sair() async {
    try {
      await context.read<AuthProvider>().sair();
    } catch (e, stack) {
      if (mounted) mostrarErro(context, e, stack: stack, onde: 'sair');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final carregando = _salvando || context.watch<AuthProvider>().carregando;

    // o voltar do android nao pula o nome
    return PopScope(
      canPop: false,
      child: AuthLayout(
        header: const AuthHeader(
          titulo: 'Como quer ser chamado?',
          subtitulo: 'É assim que a mesa vai te ver',
        ),
        rodape: TextButton(
          onPressed: carregando ? null : _sair,
          child: const Text('Sair'),
        ),
        children: [
          AutofillGroup(
            child: AppCard(
              child: CampoAuth(
                key: const ValueKey('bem-vindo-nome'),
                rotulo: 'Nome',
                controller: _nome,
                icone: Pixel.user,
                dica: 'Como a mesa te chama',
                erro: _erroNome,
                teclado: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.name],
                onChanged: _digitou,
                onSubmitted: (_) => _continuar(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Dá pra trocar depois em Ajustes.',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          BotaoAuth(
            texto: 'Continuar',
            carregando: carregando,
            onPressed: _continuar,
          ),
        ],
      ),
    );
  }
}
