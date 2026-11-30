import 'package:flutter/material.dart' hide Characters;
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/view/campaign/heroi/campanha_heroi.dart';
import 'package:grimorio/view/home/components/campanha_ativa.dart';
import 'package:grimorio/view/home/components/mesa_mestre_card.dart';
import 'package:grimorio/view/home/components/missao_ativa_card.dart';

import '../../fixtures/campanha_mock.dart';
import '../../fixtures/personagem_mock.dart';
import '../../helpers/app_teste.dart';
import '../../helpers/banco_falso.dart';

void main() {
  final valfenda = campanhasMock.firstWhere(
    (c) => c.id == 'sombras-de-valfenda',
  );

  Future<void> abrir(WidgetTester tester, [BancoFalso? banco]) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(appDeTeste(Rotas.inicio, banco: banco));
    await tester.pumpAndSettle();
  }

  // a home e uma lista preguicosa: o que esta embaixo so existe rolando
  Future<void> rolarAte(WidgetTester tester, Finder alvo) async {
    await tester.scrollUntilVisible(
      alvo,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> rolarAteOFim(WidgetTester tester) async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
    await tester.pumpAndSettle();
  }

  Finder naCampanha(String texto) => find.descendant(
    of: find.byType(CampanhaAtiva),
    matching: find.text(texto),
  );

  Finder naMissao(String texto) => find.descendant(
    of: find.byType(MissaoAtivaCard),
    matching: find.text(texto),
  );

  testWidgets('herói em Valfenda vê a campanha dele com dado real', (
    tester,
  ) async {
    await abrir(tester);
    await rolarAte(tester, naCampanha(valfenda.nome));

    expect(find.byType(CampanhaAtiva), findsOneWidget);
    expect(naCampanha(valfenda.nome), findsOneWidget);
    expect(naCampanha(valfenda.capitulo), findsOneWidget);
    expect(
      naCampanha('Sessão ${valfenda.sessaoAtual} · em andamento'),
      findsOneWidget,
    );
  });

  testWidgets('tocar a campanha abre a visão do herói', (tester) async {
    await abrir(tester);

    final card = find.descendant(
      of: find.byType(CampanhaAtiva),
      matching: find.byType(InkWell),
    );
    await rolarAte(tester, card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byType(CampanhaHeroi), findsOneWidget);
  });

  testWidgets('a missão é uma revelada, com o objetivo que o herói vê', (
    tester,
  ) async {
    await abrir(tester);
    await rolarAte(tester, naMissao('O Druida Desaparecido'));

    expect(find.byType(MissaoAtivaCard), findsOneWidget);
    expect(naMissao('O Druida Desaparecido'), findsOneWidget);
    expect(
      naMissao('Seguir os rastros até o coração da Floresta Sombria.'),
      findsOneWidget,
    );
    expect(find.text('O Altar Profanado'), findsNothing);
  });

  testWidgets('só com missões ocultas ativas o card some', (tester) async {
    final ocultas = valfenda.copyWith(
      missoes: [
        for (final m in valfenda.missoes)
          if (!m.revelada || m.estado != EstadoMissao.ativa) m,
      ],
    );
    final outras = campanhasMock.where((c) => c.id != valfenda.id);
    await abrir(tester, BancoFalso(campanhas: [ocultas, ...outras]));
    await rolarAteOFim(tester);

    expect(find.byType(CampanhaAtiva), findsOneWidget);
    expect(find.byType(MissaoAtivaCard), findsNothing);
  });

  testWidgets('herói sem campanha não vê campanha nem missão', (tester) async {
    await abrir(
      tester,
      BancoFalso(campanhas: [valfenda], personagens: [heroiSemCampanhaMock]),
    );

    expect(find.text(heroiSemCampanhaMock.nome), findsWidgets);
    await rolarAteOFim(tester);
    expect(find.byType(CampanhaAtiva), findsNothing);
    expect(find.byType(MissaoAtivaCard), findsNothing);
    expect(find.textContaining('alfenda'), findsNothing);
  });

  testWidgets('herói e Mestre vê a campanha dele e a mesa que mestra', (
    tester,
  ) async {
    final trono = campanhasMock.firstWhere((c) => c.id == 'o-trono-de-cinzas');
    expect(trono.mestreId, 'u_gustavo');
    await abrir(tester, BancoFalso(campanhas: [valfenda, trono]));

    await rolarAte(tester, naCampanha(valfenda.nome));
    expect(find.byType(CampanhaAtiva), findsOneWidget);

    final mesa = find.descendant(
      of: find.byType(MesaMestreCard),
      matching: find.text(trono.nome),
    );
    await rolarAte(tester, mesa);
    expect(mesa, findsOneWidget);
    expect(find.text('Quer jogar também? Criar herói'), findsNothing);
  });
}
