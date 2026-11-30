import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grimorio/app/providers/app_providers.dart';
import 'package:grimorio/app/theme/app_theme.dart';
import 'package:grimorio/main.dart';

import 'auth_falso.dart';
import 'banco_falso.dart';
import 'dio_falso.dart';
import 'perfil_falso.dart';
import 'ultimo_login_falso.dart';

// o banco falso enxerga como quem esta logado no auth falso
BancoFalso _banco(BancoFalso? banco, AuthServiceFalso auth) =>
    banco ?? BancoFalso(usuario: () => auth.usuarioId ?? '');

// tela solta com os providers e o banco falso, ja logado
Widget telaDeTeste(
  Widget tela, {
  DioFalso? dio,
  AuthServiceFalso? auth,
  PerfilServiceFalso? perfis,
  BancoFalso? banco,
  UltimoLoginFalso? ultimoLogin,
  bool logado = true,
}) {
  final a = auth ?? AuthServiceFalso(logado: logado);
  return AppProviders(
    api: clienteFalso(dio ?? DioFalso()),
    auth: a,
    perfis: perfis ?? PerfilServiceFalso(),
    banco: _banco(banco, a).servicos,
    ultimoLogin: ultimoLogin ?? UltimoLoginFalso(),
    child: MaterialApp(theme: AppTheme.dark, home: tela),
  );
}

// app inteiro aberto numa rota, a api responde pelo dio falso
// perfilSemNome cai no /bem-vindo; perfilCarregando segura no /carregando
Widget appDeTeste(
  String rota, {
  DioFalso? dio,
  AuthServiceFalso? auth,
  PerfilServiceFalso? perfis,
  BancoFalso? banco,
  UltimoLoginFalso? ultimoLogin,
  bool logado = true,
  bool perfilSemNome = false,
  bool perfilCarregando = false,
  bool mostrarApple = true,
}) {
  final a = auth ?? AuthServiceFalso(logado: logado);
  final p = perfis ?? PerfilServiceFalso(semNome: perfilSemNome);
  if (perfilCarregando) p.segurar ??= Completer<void>();
  return GrimorioApp(
    inicial: rota,
    api: clienteFalso(dio ?? DioFalso()),
    auth: a,
    perfis: p,
    banco: _banco(banco, a).servicos,
    ultimoLogin: ultimoLogin ?? UltimoLoginFalso(),
    mostrarApple: mostrarApple,
  );
}
