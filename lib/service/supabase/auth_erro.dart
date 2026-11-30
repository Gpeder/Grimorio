import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grimorio/app/log/erro_amigavel.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum TipoErroAuth {
  credenciaisInvalidas('E-mail ou senha errados.'),
  emailNaoConfirmado('Confirme seu e-mail para entrar.'),
  emailJaUsado('Esse e-mail já tem conta. Tente entrar.'),
  emailInvalido('Esse e-mail não é válido. Confira e tente de novo.'),
  senhaFraca('Use 8 ou mais caracteres, com letra e número.'),
  senhaIgual('A senha nova precisa ser diferente da antiga.'),
  codigoInvalido('Código errado ou vencido.'),
  muitasTentativas('Muitas tentativas. Espere um pouco.'),
  semConexao('Sem conexão. Confira a internet.'),
  semConfiguracao('O app está sem a configuração do servidor.'),
  indisponivel('Esse jeito de entrar ainda não está disponível. Use o e-mail.'),
  // fechou a janela do google ou da apple, a tela nao mostra nada
  cancelado(''),
  desconhecido('Algo deu errado. Tente de novo.');

  const TipoErroAuth(this.mensagem);
  final String mensagem;
}

class AuthErro implements Exception, ErroAmigavel {
  const AuthErro(this.tipo, {this.codigo});

  final TipoErroAuth tipo;

  // code original do supabase, so para o log
  final String? codigo;

  // em portugues, pronta para o mostrarAviso
  @override
  String get mensagem => tipo.mensagem;

  // traduz qualquer erro do supabase ou da rede
  factory AuthErro.de(Object erro) => switch (erro) {
    AuthErro() => erro,
    AuthRetryableFetchException() => const AuthErro(TipoErroAuth.semConexao),
    AuthException(:final code, :final statusCode, :final message) => AuthErro(
      tipoDoCodigo(code, status: statusCode, mensagem: message),
      codigo: code ?? statusCode,
    ),
    SocketException() ||
    TimeoutException() ||
    HttpException() => const AuthErro(TipoErroAuth.semConexao),
    GoogleSignInException(:final code, :final description) => switch (code) {
      GoogleSignInExceptionCode.canceled => const AuthErro(
        TipoErroAuth.cancelado,
      ),
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError ||
      GoogleSignInExceptionCode.uiUnavailable => AuthErro(
        TipoErroAuth.indisponivel,
        codigo: code.name,
      ),
      _ => AuthErro(_rede(description), codigo: code.name),
    },
    SignInWithAppleAuthorizationException(:final code, :final message) =>
      code == AuthorizationErrorCode.canceled
          ? const AuthErro(TipoErroAuth.cancelado)
          : AuthErro(_rede(message), codigo: code.name),
    SignInWithAppleNotSupportedException() => const AuthErro(
      TipoErroAuth.indisponivel,
    ),
    SignInWithAppleException() => const AuthErro(TipoErroAuth.desconhecido),
    PlatformException(:final code, :final message) => AuthErro(
      _rede('$code $message'),
      codigo: code,
    ),
    _ => const AuthErro(TipoErroAuth.desconhecido),
  };

  // os pacotes do google e da apple so dizem que e rede pelo texto
  static TipoErroAuth _rede(String? texto) {
    final t = texto?.toLowerCase() ?? '';
    final rede = t.contains('network') || t.contains('internet');
    return rede ? TipoErroAuth.semConexao : TipoErroAuth.desconhecido;
  }

  // code da api, com o texto como reserva para servidor antigo
  static TipoErroAuth tipoDoCodigo(
    String? code, {
    String? status,
    String? mensagem,
  }) {
    final porCodigo = switch (code) {
      'invalid_credentials' => TipoErroAuth.credenciaisInvalidas,
      'email_not_confirmed' => TipoErroAuth.emailNaoConfirmado,
      'user_already_exists' || 'email_exists' => TipoErroAuth.emailJaUsado,
      'email_address_invalid' => TipoErroAuth.emailInvalido,
      'weak_password' => TipoErroAuth.senhaFraca,
      'same_password' => TipoErroAuth.senhaIgual,
      'otp_expired' => TipoErroAuth.codigoInvalido,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => TipoErroAuth.muitasTentativas,
      _ => null,
    };
    if (porCodigo != null) return porCodigo;
    if (status == '429') return TipoErroAuth.muitasTentativas;

    final texto = mensagem?.toLowerCase() ?? '';
    if (texto.contains('invalid login credentials')) {
      return TipoErroAuth.credenciaisInvalidas;
    }
    if (texto.contains('email not confirmed')) {
      return TipoErroAuth.emailNaoConfirmado;
    }
    if (texto.contains('token has expired or is invalid')) {
      return TipoErroAuth.codigoInvalido;
    }
    return TipoErroAuth.desconhecido;
  }

  // so para o log, nunca para a tela
  @override
  String toString() => 'AuthErro(${tipo.name}, codigo: $codigo)';
}
