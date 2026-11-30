import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/view/auth/carregando_conta.dart';
import 'package:grimorio/view/home/home.dart';

import '../../helpers/app_teste.dart';
import '../../helpers/auth_teste.dart';
import '../../helpers/perfil_falso.dart';

void main() {
  // perfil que falha na primeira busca
  Future<PerfilServiceFalso> abrirComErro(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final perfis = PerfilServiceFalso()..proximoErro = StateError('rede caiu');
    await tester.pumpWidget(appDeTeste(Rotas.inicio, perfis: perfis));
    await tester.pumpAndSettle();
    return perfis;
  }

  testWidgets('erro no perfil mostra a mensagem e tenta de novo', (
    tester,
  ) async {
    final perfis = await abrirComErro(tester);

    expect(rotaAtual(tester), Rotas.carregando);
    expect(find.byType(CarregandoConta), findsOneWidget);
    expect(find.text('Algo deu errado'), findsOneWidget);
    semErroTecnico();
    final buscas = perfis.buscas;

    await tocarTexto(tester, 'Tentar de novo');

    expect(perfis.buscas, buscas + 1);
    expect(rotaAtual(tester), Rotas.inicio);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('"Sair" no erro volta para /entrar', (tester) async {
    await abrirComErro(tester);
    await tocarTexto(tester, 'Sair');
    expect(rotaAtual(tester), Rotas.entrar);
  });
}
