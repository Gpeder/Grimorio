import 'package:flutter/material.dart' hide Characters;
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/components/navegacao_bottom_bar.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/view/characters/characters.dart';
import 'package:grimorio/view/characters/new_hero/new_hero.dart';
import 'package:grimorio/view/grimoire/grimoire.dart';
import 'package:grimorio/view/home/home.dart';
import 'package:provider/provider.dart';

import '../fixtures/usuario_mock.dart';
import '../helpers/app_teste.dart';
import '../helpers/auth_falso.dart';

void main() {
  Future<void> abrir(
    WidgetTester tester, {
    String rota = Rotas.inicio,
    AuthServiceFalso? auth,
    double altura = 2796,
  }) async {
    tester.view.physicalSize = Size(1800, altura);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(appDeTeste(rota, auth: auth));
    await tester.pumpAndSettle();
  }

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Navigator).first));

  String rotaAtual(WidgetTester tester) => router(tester).state.uri.path;

  int marcado(WidgetTester tester) => tester
      .widget<NavegacaoBottomBar>(find.byType(NavegacaoBottomBar))
      .selectedIndex;

  Finder naBarra(String texto) => find.descendant(
    of: find.byType(NavegacaoBottomBar),
    matching: find.text(texto),
  );

  Future<void> tocarAba(WidgetTester tester, String aba) async {
    await tester.tap(naBarra(aba));
    await tester.pumpAndSettle();
  }

  bool barraVisivel(WidgetTester tester, Type tela) =>
      BottomBarScope.of(tester.element(find.byType(tela).first))
          .isVisible
          .value;

  const abas = [
    ('Início', Rotas.inicio),
    ('Heróis', Rotas.herois),
    ('Campanhas', Rotas.campanhas),
    ('Grimório', Rotas.grimorio),
    ('Ajustes', Rotas.ajustes),
  ];

  Future<void> conferirAbas(WidgetTester tester) async {
    for (final (i, (aba, rota)) in abas.indexed.toList().reversed) {
      await tocarAba(tester, aba);
      expect(rotaAtual(tester), rota, reason: aba);
      expect(marcado(tester), i, reason: aba);
    }
  }

  testWidgets('cada uma das 5 abas leva para a rota e marca o item', (
    tester,
  ) async {
    await abrir(tester);
    await conferirAbas(tester);
  });

  testWidgets('criar herói fica dentro da aba, com a barra', (tester) async {
    await abrir(tester, rota: Rotas.novoHeroiCompleto);

    expect(find.byType(NewHero), findsOneWidget);
    expect(find.byType(NavegacaoBottomBar), findsOneWidget);
    expect(marcado(tester), 1);

    // o rodape do passo fica acima da barra
    final continuar = tester.getRect(
      find.widgetWithText(ElevatedButton, 'Continuar'),
    );
    final barra = tester.getRect(find.byType(BottomBarCenterAction));
    expect(continuar.bottom, lessThan(barra.top));
  });

  testWidgets('em /herois/novo, Início vai para a Home', (tester) async {
    await abrir(tester, rota: Rotas.novoHeroiCompleto);

    await tocarAba(tester, 'Início');
    expect(rotaAtual(tester), Rotas.inicio);
    expect(find.byType(Home), findsOneWidget);
    expect(marcado(tester), 0);
  });

  testWidgets('em /herois/novo, tocar em Heróis volta para a raiz', (
    tester,
  ) async {
    await abrir(tester, rota: Rotas.novoHeroiCompleto);

    await tocarAba(tester, 'Heróis');
    expect(rotaAtual(tester), Rotas.herois);
    expect(find.byType(NewHero), findsNothing);
    expect(find.byType(Characters), findsOneWidget);
  });

  testWidgets('barra escondida ao rolar volta ao trocar de aba', (
    tester,
  ) async {
    // tela baixa para o grimorio rolar
    await abrir(tester, rota: Rotas.grimorio, altura: 1500);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(barraVisivel(tester, Grimoire), isFalse);

    router(tester).go(Rotas.inicio);
    await tester.pumpAndSettle();
    expect(barraVisivel(tester, Home), isTrue);
  });

  testWidgets('o router é o mesmo depois de o auth avisar', (tester) async {
    final auth = AuthServiceFalso();
    await abrir(tester, auth: auth);
    final antes = router(tester);

    final provider = tester.element(find.byType(Home)).read<AuthProvider>();
    await provider.cancelarRecuperacao();
    await tester.pumpAndSettle();
    expect(identical(router(tester), antes), isTrue);

    // sair e entrar de novo
    await provider.sair();
    await tester.pumpAndSettle();
    expect(rotaAtual(tester), Rotas.entrar);
    await provider.entrar(usuarioMock.email, AuthServiceFalso.senhaMock);
    await tester.pumpAndSettle();

    expect(identical(router(tester), antes), isTrue);
    expect(rotaAtual(tester), Rotas.inicio);
    await conferirAbas(tester);
  });
}
