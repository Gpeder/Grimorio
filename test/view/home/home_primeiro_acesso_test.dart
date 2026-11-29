import 'package:flutter/material.dart' hide Characters;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/components/navegacao_bottom_bar.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/view/campaign/components/nova_campanha_sheet.dart';
import 'package:grimorio/view/characters/characters.dart';
import 'package:grimorio/view/characters/new_hero/new_hero.dart';
import 'package:grimorio/view/home/home.dart';

import '../../helpers/app_teste.dart';
import '../../helpers/banco_falso.dart';

void main() {
  // conta nova: logado, sem heroi e sem campanha
  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appDeTeste(
        Rotas.inicio,
        banco: BancoFalso(campanhas: const [], personagens: const []),
      ),
    );
    await tester.pumpAndSettle();
  }

  // com a query, para ver que o ?nova=1 saiu
  String rotaAtual(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri
          .toString();

  int marcado(WidgetTester tester) => tester
      .widget<NavegacaoBottomBar>(find.byType(NavegacaoBottomBar))
      .selectedIndex;

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Finder naBarra(String texto) => find.descendant(
    of: find.byType(NavegacaoBottomBar),
    matching: find.text(texto),
  );

  final criarHeroi = find.widgetWithText(
    ElevatedButton,
    'Criar primeiro herói',
  );
  final criarCampanha = find.descendant(
    of: find.byType(Home),
    matching: find.widgetWithText(OutlinedButton, 'Criar campanha'),
  );

  testWidgets('mostra o card de primeiro acesso', (tester) async {
    await abrir(tester);

    expect(find.text('PRIMEIRO ACESSO'), findsOneWidget);
    expect(criarHeroi, findsOneWidget);
    expect(criarCampanha, findsOneWidget);
  });

  testWidgets('criar primeiro herói abre na aba Heróis; voltar cai na lista', (
    tester,
  ) async {
    await abrir(tester);

    await tocar(tester, criarHeroi);
    expect(find.byType(NewHero), findsOneWidget);
    expect(find.text('PASSO 1 DE 9'), findsOneWidget);
    expect(rotaAtual(tester), Rotas.novoHeroiCompleto);
    expect(marcado(tester), 1);
    expect(find.byType(NavegacaoBottomBar), findsOneWidget);

    // botao voltar do android
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(NewHero), findsNothing);
    expect(rotaAtual(tester), Rotas.herois);
    expect(find.byType(Characters), findsOneWidget);
    expect(find.text('Nenhum herói ainda'), findsOneWidget);
    expect(marcado(tester), 1);
  });

  testWidgets('criar campanha abre a aba Campanhas com o sheet', (
    tester,
  ) async {
    await abrir(tester);

    await tocar(tester, criarCampanha);
    expect(rotaAtual(tester), Rotas.campanhas);
    expect(marcado(tester), NavegacaoBottomBar.indiceCentral);
    expect(find.byType(NovaCampanhaSheet), findsOneWidget);

    // criar funciona como pelo botao da tela
    await tester.enterText(
      find.byKey(const ValueKey('campanha-nome')),
      'A Torre Negra',
    );
    await tocar(tester, find.widgetWithText(ElevatedButton, 'Criar'));
    expect(find.byType(NovaCampanhaSheet), findsNothing);
    expect(find.text('A Torre Negra'), findsWidgets);
  });

  testWidgets('fechar o sheet e voltar para a aba não abre de novo', (
    tester,
  ) async {
    await abrir(tester);

    await tocar(tester, criarCampanha);
    expect(find.byType(NovaCampanhaSheet), findsOneWidget);

    // fecha sem criar
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(NovaCampanhaSheet), findsNothing);
    expect(rotaAtual(tester), Rotas.campanhas);
    expect(find.text('Nenhuma campanha'), findsOneWidget);

    await tocar(tester, naBarra('Grimório'));
    await tocar(tester, naBarra('Campanhas'));
    expect(rotaAtual(tester), Rotas.campanhas);
    expect(find.byType(NovaCampanhaSheet), findsNothing);

    await tocar(tester, naBarra('Início'));
    await tocar(tester, naBarra('Campanhas'));
    expect(find.byType(NovaCampanhaSheet), findsNothing);
  });
}
