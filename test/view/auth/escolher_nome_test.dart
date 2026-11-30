import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/view/auth/escolher_nome.dart';
import 'package:grimorio/view/auth/login.dart';
import 'package:grimorio/view/home/home.dart';

import '../../helpers/app_teste.dart';
import '../../helpers/auth_falso.dart';
import '../../helpers/auth_teste.dart';
import '../../helpers/perfil_falso.dart';

void main() {
  Future<(AuthServiceFalso, PerfilServiceFalso)> abrir(
    WidgetTester tester, {
    String? nomeDoProvedor,
  }) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final auth = AuthServiceFalso(nomeDoProvedor: nomeDoProvedor);
    final perfis = PerfilServiceFalso.semNome();
    await tester.pumpWidget(
      appDeTeste(Rotas.inicio, auth: auth, perfis: perfis),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EscolherNome), findsOneWidget);
    return (auth, perfis);
  }

  String textoDoCampo(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('bem-vindo-nome')),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  testWidgets('mostra o título e a dica, sem botão voltar', (tester) async {
    await abrir(tester);
    expect(find.text('Como quer ser chamado?'), findsOneWidget);
    expect(find.text('É assim que a mesa vai te ver'), findsOneWidget);
    expect(find.text('Dá pra trocar depois em Ajustes.'), findsOneWidget);
    expect(find.byTooltip('Voltar'), findsNothing);
  });

  testWidgets('vem preenchido com o nome do provedor', (tester) async {
    await abrir(tester, nomeDoProvedor: 'Bruno Lima');
    expect(textoDoCampo(tester), 'Bruno Lima');
  });

  testWidgets('nome do provedor longo vem cortado em 40', (tester) async {
    await abrir(tester, nomeDoProvedor: 'A' * 60);
    expect(textoDoCampo(tester), 'A' * 40);
  });

  testWidgets('vazio avisa "Digite seu nome."', (tester) async {
    final (_, perfis) = await abrir(tester);
    await tocarTexto(tester, 'Continuar');
    expect(find.text('Digite seu nome.'), findsOneWidget);
    expect(perfis.atualizacoes, isEmpty);
  });

  testWidgets('uma letra avisa o tamanho', (tester) async {
    await abrir(tester);
    await digitar(tester, 'bem-vindo-nome', 'A');
    await tocarTexto(tester, 'Continuar');
    expect(find.text('Nome entre 2 e 40 letras.'), findsOneWidget);
  });

  testWidgets('nome certo salva só o nome e abre a Home', (tester) async {
    final (_, perfis) = await abrir(tester);
    await digitar(tester, 'bem-vindo-nome', 'Gustavo');
    await tocarTexto(tester, 'Continuar');

    expect(perfis.atualizacoes, [
      {'nome': 'Gustavo'},
    ]);
    expect(rotaAtual(tester), Rotas.inicio);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('falha ao salvar mostra o erro e fica na tela', (tester) async {
    final (_, perfis) = await abrir(tester);
    await digitar(tester, 'bem-vindo-nome', 'Gustavo');
    perfis.proximoErro = StateError('rede caiu');
    await tocarTexto(tester, 'Continuar');

    expect(rotaAtual(tester), Rotas.bemVindo);
    expect(find.text('Algo deu errado'), findsOneWidget);
    semErroTecnico();
  });

  testWidgets('"Sair" volta para /entrar', (tester) async {
    await abrir(tester);
    await tocarTexto(tester, 'Sair');
    expect(rotaAtual(tester), Rotas.entrar);
    expect(find.byType(Login), findsOneWidget);
  });

  testWidgets('o voltar do Android não sai da tela', (tester) async {
    await abrir(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(rotaAtual(tester), Rotas.bemVindo);
  });
}
