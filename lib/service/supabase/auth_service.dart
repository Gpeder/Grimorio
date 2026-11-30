import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grimorio/app/config/ambiente.dart';
import 'package:grimorio/app/log/app_log.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/service/supabase/auth_erro.dart';
import 'package:grimorio/service/supabase/perfil_service.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// contrato do login, os testes usam um falso
abstract class AuthService {
  String? get usuarioId;
  String? get email;
  Stream<bool> get logadoMudou;

  // nome que veio do google/apple (full_name ou name), null se nao veio
  String? get nomeDoProvedor;
  Future<void> entrar(String email, String senha);
  Future<void> entrarComGoogle();

  // no android abre o navegador e volta antes do login: a sessao chega
  // depois pelo logadoMudou
  Future<void> entrarComApple();
  Future<void> cadastrar(String nome, String email, String senha);
  Future<void> confirmarCadastro(String email, String codigo);
  Future<void> reenviarConfirmacao(String email);
  Future<void> pedirCodigoSenha(String email);
  Future<void> confirmarCodigoSenha(String email, String codigo);
  Future<void> trocarSenha(String novaSenha);
  Future<void> sair();
}

// TODO(apple): ao apagar a conta, revogar o token da apple (exigencia da app store para quem usa sign in with apple)
class SupabaseAuthService implements AuthService {
  SupabaseAuthService({this._cliente, this._perfis});

  final GoTrueClient? _cliente;

  // para salvar o nome que a apple manda so no primeiro login
  final PerfilService? _perfis;

  static const _escoposGoogle = ['email', 'profile'];
  static const _maxNome = 40;

  // o google so aceita um initialize
  static Future<void>? _googleIniciado;

  // sem env.json o supabase nao foi iniciado
  GoTrueClient? get _auth =>
      _cliente ?? (Ambiente.configurado ? Supabase.instance.client.auth : null);

  @override
  String? get usuarioId => _auth?.currentUser?.id;

  @override
  String? get email => _auth?.currentUser?.email;

  @override
  Stream<bool> get logadoMudou =>
      _auth?.onAuthStateChange.map((s) => s.session != null).distinct() ??
      const Stream.empty();

  @override
  String? get nomeDoProvedor {
    final dados = _auth?.currentUser?.userMetadata ?? const {};
    for (final chave in ['full_name', 'name']) {
      final nome = dados[chave];
      if (nome is String && nome.trim().isNotEmpty) return nome.trim();
    }
    return null;
  }

  @override
  Future<void> entrar(String email, String senha) => _rodar(
    'entrar',
    (auth) => auth.signInWithPassword(email: email, password: senha),
  );

  @override
  Future<void> entrarComGoogle() => _rodar('entrarComGoogle', (auth) async {
    if (!Ambiente.googleConfigurado) {
      AppLog.erro(TagLog.auth, 'google sem client id web no env.json');
      throw const AuthErro(TipoErroAuth.indisponivel);
    }
    await _iniciarGoogle();
    final conta = await GoogleSignIn.instance.authenticate();

    final idToken = conta.authentication.idToken;
    if (idToken == null) throw const AuthErro(TipoErroAuth.desconhecido);

    final cliente = conta.authorizationClient;
    final autorizacao =
        await cliente.authorizationForScopes(_escoposGoogle) ??
        await cliente.authorizeScopes(_escoposGoogle);

    await auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: autorizacao.accessToken,
    );
  });

  // no ios o client id e o do cliente ios; no android vale o web
  Future<void> _iniciarGoogle() async {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    try {
      await (_googleIniciado ??= GoogleSignIn.instance.initialize(
        serverClientId: Ambiente.googleWebClientId,
        clientId: ios && Ambiente.googleIosClientId.isNotEmpty
            ? Ambiente.googleIosClientId
            : null,
      ));
    } catch (_) {
      // deixa tentar de novo no proximo toque
      _googleIniciado = null;
      rethrow;
    }
  }

  @override
  Future<void> entrarComApple() => _rodar('entrarComApple', (auth) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _appleNoNavegador(auth);
    }
    final rawNonce = auth.generateRawNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final credencial = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final idToken = credencial.identityToken;
    if (idToken == null) throw const AuthErro(TipoErroAuth.desconhecido);

    await auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );

    final nome = [credencial.givenName, credencial.familyName]
        .whereType<String>()
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .join(' ');
    if (nome.isNotEmpty) await _salvarNomeApple(auth, nome);
  });

  // sem sdk da apple no android; por aqui a apple nao manda o nome
  Future<void> _appleNoNavegador(GoTrueClient auth) async {
    final abriu = await auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: Rotas.callbackAuth,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    if (!abriu) throw const AuthErro(TipoErroAuth.desconhecido);
  }

  // a apple so manda o nome no primeiro login; erro aqui nao desfaz o login
  Future<void> _salvarNomeApple(GoTrueClient auth, String nome) async {
    try {
      await auth.updateUser(UserAttributes(data: {'full_name': nome}));
      final id = auth.currentUser?.id;
      final perfis = _perfis;
      final cortado = _cortar(nome);
      if (id == null || perfis == null || cortado.length < 2) return;
      final perfil = await perfis.buscar(id);
      if (perfil.nome.trim().isEmpty) {
        await perfis.atualizar(id, {'nome': cortado});
      }
    } catch (e, stack) {
      AppLog.erro(TagLog.auth, 'salvar nome da apple', erro: e, stack: stack);
    }
  }

  String _cortar(String nome) {
    final limpo = nome.trim();
    return limpo.length <= _maxNome
        ? limpo
        : limpo.substring(0, _maxNome).trim();
  }

  @override
  Future<void> cadastrar(String nome, String email, String senha) =>
      _rodar('cadastrar', (auth) async {
        final r = await auth.signUp(
          email: email,
          password: senha,
          data: {'nome': nome},
        );
        // e-mail com conta volta um usuario falso sem identities
        if (r.user?.identities?.isEmpty ?? false) {
          throw const AuthErro(TipoErroAuth.emailJaUsado);
        }
      });

  @override
  Future<void> confirmarCadastro(String email, String codigo) => _rodar(
    'confirmarCadastro',
    (auth) => auth.verifyOTP(type: OtpType.signup, email: email, token: codigo),
  );

  @override
  Future<void> reenviarConfirmacao(String email) => _rodar(
    'reenviarConfirmacao',
    (auth) => auth.resend(type: OtpType.signup, email: email),
  );

  @override
  Future<void> pedirCodigoSenha(String email) =>
      _rodar('pedirCodigoSenha', (auth) => auth.resetPasswordForEmail(email));

  // o codigo certo ja cria a sessao
  @override
  Future<void> confirmarCodigoSenha(String email, String codigo) => _rodar(
    'confirmarCodigoSenha',
    (auth) =>
        auth.verifyOTP(type: OtpType.recovery, email: email, token: codigo),
  );

  @override
  Future<void> trocarSenha(String novaSenha) => _rodar(
    'trocarSenha',
    (auth) => auth.updateUser(UserAttributes(password: novaSenha)),
  );

  // sem o signOut do google o proximo toque entra direto na mesma conta
  @override
  Future<void> sair() => _rodar('sair', (auth) async {
    await auth.signOut();
    await _sairDoGoogle();
  });

  Future<void> _sairDoGoogle() async {
    if (!Ambiente.googleConfigurado) return;
    try {
      await _iniciarGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (e, stack) {
      AppLog.erro(TagLog.auth, 'sair do google', erro: e, stack: stack);
    }
  }

  // todo erro sai como AuthErro, logado com a stack
  Future<void> _rodar(
    String onde,
    Future<void> Function(GoTrueClient auth) acao,
  ) async {
    final auth = _auth;
    if (auth == null) {
      AppLog.erro(TagLog.auth, '$onde: supabase nao configurado (env.json)');
      throw const AuthErro(TipoErroAuth.semConfiguracao);
    }
    try {
      await acao(auth);
      AppLog.info(TagLog.auth, '$onde ok');
    } catch (e, stack) {
      final erro = AuthErro.de(e);
      if (erro.tipo == TipoErroAuth.cancelado) {
        AppLog.info(TagLog.auth, '$onde: cancelado');
      } else {
        AppLog.erro(
          TagLog.auth,
          '$onde: ${erro.tipo.name}',
          erro: e,
          stack: stack,
        );
      }
      throw erro;
    }
  }
}
