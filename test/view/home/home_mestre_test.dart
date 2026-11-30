import 'package:flutter/material.dart' hide Characters;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/components/navegacao_bottom_bar.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/model/personagem.dart';
import 'package:grimorio/view/campaign/campaign.dart';
import 'package:grimorio/view/campaign/mestre/campanha_mestre.dart';
import 'package:grimorio/view/characters/new_hero/new_hero.dart';
import 'package:grimorio/view/home/components/mesa_mestre_card.dart';
import 'package:grimorio/view/home/components/missao_ativa_card.dart';

import '../../fixtures/campanha_mock.dart';
import '../../fixtures/personagem_mock.dart';
import '../../helpers/app_teste.dart';
import '../../helpers/banco_falso.dart';

void main() {
  // u_gustavo e o mestre do trono
  final trono = campanhasMock.firstWhere((c) => c.id == 'o-trono-de-cinzas');

  Future<void> abrir(
    WidgetTester tester, {
    required List<Campanha> campanhas,
    List<Personagem> personagens = const [],
  }) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appDeTeste(
        Rotas.inicio,
        banco: BancoFalso(campanhas: campanhas, personagens: personagens),
      ),
    );
    await tester.pumpAndSettle();
  }

  String rotaAtual(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri.path;

  int marcado(WidgetTester tester) => tester
      .widget<NavegacaoBottomBar>(find.byType(NavegacaoBottomBar))
      .selectedIndex;

  // a home e uma lista preguicosa: o que esta embaixo so existe rolando
  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.scrollUntilVisible(
      alvo,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Finder naMesa(String texto) => find.descendant(
    of: find.byType(MesaMestreCard),
    matching: find.text(texto),
  );

  group('só Mestre', () {
    testWidgets('mostra a mesa com o código e nada de primeiro acesso', (
      tester,
    ) async {
      await abrir(tester, campanhas: [trono]);

      expect(find.text('SUA MESA'), findsOneWidget);
      expect(naMesa('O Trono de Cinzas'), findsOneWidget);
      expect(naMesa(trono.codigoConvite), findsOneWidget);
      expect(find.text('PRIMEIRO ACESSO'), findsNothing);
      expect(find.text('Nenhum herói ainda'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Criar herói'), findsNothing);
      expect(find.text('Quer jogar também? Criar herói'), findsOneWidget);
    });

    testWidgets('"Quer jogar também?" abre o novo herói na aba Heróis', (
      tester,
    ) async {
      await abrir(tester, campanhas: [trono]);

      await tocar(tester, find.text('Quer jogar também? Criar herói'));

      expect(rotaAtual(tester), Rotas.novoHeroiCompleto);
      expect(find.byType(NewHero), findsOneWidget);
      expect(marcado(tester), 1);
    });

    testWidgets('"Abrir mesa" abre a visão do Mestre dessa campanha', (
      tester,
    ) async {
      await abrir(tester, campanhas: [trono]);

      await tocar(tester, find.text('Abrir mesa'));

      expect(rotaAtual(tester), '${Rotas.campanhas}/${trono.id}');
      expect(find.byType(CampanhaMestre), findsOneWidget);
    });

    testWidgets('sem heróis na mesa pede para mandar o código', (tester) async {
      await abrir(tester, campanhas: [trono]);
      expect(
        naMesa('Nenhum herói ainda. Mande o código pro grupo.'),
        findsOneWidget,
      );
    });

    testWidgets('com um herói na mesa conta "1 herói"', (tester) async {
      await abrir(tester, campanhas: [trono], personagens: const [kaelMock]);
      expect(naMesa('1 herói'), findsOneWidget);
    });

    testWidgets('mestre de 1 não vê "Ver todas"', (tester) async {
      await abrir(tester, campanhas: [trono]);
      expect(find.textContaining('Ver todas'), findsNothing);
    });

    testWidgets('missão oculta aparece para o Mestre', (tester) async {
      final oculta = trono.copyWith(
        missoes: [for (final m in trono.missoes) m.copyWith(revelada: false)],
      );
      await abrir(tester, campanhas: [oculta]);

      await tester.scrollUntilVisible(
        find.text('A Coroa Partida'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: find.byType(MissaoAtivaCard),
          matching: find.text('A Coroa Partida'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Mestre de 2 campanhas', () {
    final torre = trono.copyWith(
      id: 'a-torre-negra',
      nome: 'A Torre Negra',
      codigoConvite: 'TORR-08',
      emSessao: true,
      missoes: const [],
    );

    testWidgets('destaca a que está em sessão', (tester) async {
      await abrir(tester, campanhas: [trono, torre]);

      expect(naMesa('A Torre Negra'), findsOneWidget);
      expect(naMesa('O Trono de Cinzas'), findsNothing);
      expect(naMesa('Em sessão'), findsOneWidget);
      expect(naMesa('TORR-08'), findsOneWidget);
    });

    testWidgets('"Ver todas (2)" vai para a aba Campanhas', (tester) async {
      await abrir(tester, campanhas: [trono, torre]);

      await tocar(tester, find.text('Ver todas (2)'));

      expect(rotaAtual(tester), Rotas.campanhas);
      expect(find.byType(Campaign), findsOneWidget);
    });
  });
}
