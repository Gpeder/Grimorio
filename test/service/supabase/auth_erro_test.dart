import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grimorio/app/log/mensagem_erro.dart';
import 'package:grimorio/service/supabase/auth_erro.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('cada code do supabase vira o tipo certo', () {
    const tabela = {
      'invalid_credentials': TipoErroAuth.credenciaisInvalidas,
      'email_not_confirmed': TipoErroAuth.emailNaoConfirmado,
      'user_already_exists': TipoErroAuth.emailJaUsado,
      'email_exists': TipoErroAuth.emailJaUsado,
      'email_address_invalid': TipoErroAuth.emailInvalido,
      'weak_password': TipoErroAuth.senhaFraca,
      'same_password': TipoErroAuth.senhaIgual,
      'otp_expired': TipoErroAuth.codigoInvalido,
      'over_email_send_rate_limit': TipoErroAuth.muitasTentativas,
      'over_request_rate_limit': TipoErroAuth.muitasTentativas,
    };
    for (final MapEntry(key: code, value: tipo) in tabela.entries) {
      final erro = AuthErro.de(AuthApiException('x', code: code));
      expect(erro.tipo, tipo, reason: code);
    }
  });

  test('status 429 sem code é muitas tentativas', () {
    expect(
      AuthErro.de(const AuthException('x', statusCode: '429')).tipo,
      TipoErroAuth.muitasTentativas,
    );
  });

  test('servidor antigo sem code usa o texto', () {
    expect(
      AuthErro.de(const AuthException('Token has expired or is invalid')).tipo,
      TipoErroAuth.codigoInvalido,
    );
    expect(
      AuthErro.de(const AuthException('Invalid login credentials')).tipo,
      TipoErroAuth.credenciaisInvalidas,
    );
  });

  test('senha fraca do gotrue', () {
    final e = AuthWeakPasswordException(
      message: 'x',
      statusCode: '422',
      reasons: const ['length'],
    );
    expect(AuthErro.de(e).tipo, TipoErroAuth.senhaFraca);
  });

  test('sem rede vira semConexao', () {
    expect(
      AuthErro.de(AuthRetryableFetchException(message: 'x')).tipo,
      TipoErroAuth.semConexao,
    );
    expect(
      AuthErro.de(const SocketException('sem rede')).tipo,
      TipoErroAuth.semConexao,
    );
  });

  test('desconhecido vira desconhecido', () {
    expect(
      AuthErro.de(const AuthApiException('x', code: 'nao_existe')).tipo,
      TipoErroAuth.desconhecido,
    );
    expect(AuthErro.de(StateError('x')).tipo, TipoErroAuth.desconhecido);
  });

  test('mensagemDeErro usa o texto amigável do AuthErro', () {
    expect(
      mensagemDeErro(const AuthErro(TipoErroAuth.credenciaisInvalidas)),
      'E-mail ou senha errados.',
    );
  });

  group('google e apple', () {
    test('cancelar o google vira cancelado, sem mensagem', () {
      final erro = AuthErro.de(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );
      expect(erro.tipo, TipoErroAuth.cancelado);
      expect(erro.mensagem, isEmpty);
    });

    test('cancelar a apple vira cancelado', () {
      final erro = AuthErro.de(
        const SignInWithAppleAuthorizationException(
          code: AuthorizationErrorCode.canceled,
          message: 'The user canceled',
        ),
      );
      expect(erro.tipo, TipoErroAuth.cancelado);
    });

    test('configuração errada do google vira indisponível', () {
      final erro = AuthErro.de(
        const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError,
        ),
      );
      expect(erro.tipo, TipoErroAuth.indisponivel);
      expect(erro.mensagem, contains('Use o e-mail'));
    });

    test('rede caída nos pacotes vira sem conexão', () {
      expect(
        AuthErro.de(
          const GoogleSignInException(
            code: GoogleSignInExceptionCode.unknownError,
            description: 'Network error',
          ),
        ).tipo,
        TipoErroAuth.semConexao,
      );
      expect(
        AuthErro.de(PlatformException(code: 'network_error')).tipo,
        TipoErroAuth.semConexao,
      );
    });

    test('resto vira desconhecido', () {
      expect(
        AuthErro.de(
          const GoogleSignInException(
            code: GoogleSignInExceptionCode.interrupted,
          ),
        ).tipo,
        TipoErroAuth.desconhecido,
      );
      expect(
        AuthErro.de(
          const SignInWithAppleAuthorizationException(
            code: AuthorizationErrorCode.failed,
            message: 'x',
          ),
        ).tipo,
        TipoErroAuth.desconhecido,
      );
    });
  });
}
