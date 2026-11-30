import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/router/app_router.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/controller/auth/auth_provider.dart';
import 'package:grimorio/controller/settings/usuario_provider.dart';
import 'package:grimorio/model/usuario.dart';
import 'package:grimorio/view/auth/carregando_conta.dart';
import 'package:grimorio/view/auth/escolher_nome.dart';
import 'package:grimorio/view/auth/login.dart';
import 'package:grimorio/view/home/home.dart';
import 'package:provider/provider.dart';

import '../fixtures/usuario_mock.dart';
import '../helpers/app_teste.dart';
import '../helpers/auth_falso.dart';
import '../helpers/auth_teste.dart';
import '../helpers/perfil_falso.dart';

void main() {
  testWidgets('deslogado em /herois vai para /entrar', (tester) async {
    await abrirAuth(tester, Rotas.herois);
    expect(rotaAtual(tester), Rotas.entrar);
    expect(find.byType(Login), findsOneWidget);
  });

  testWidgets('abre no login quando ninguém está logado', (tester) async {
    await abrirAuth(tester, Rotas.inicio);
    expect(rotaAtual(tester), Rotas.entrar);
  });

  testWidgets('logado em /entrar vai para /inicio', (tester) async {
    await tester.pumpWidget(appDeTeste(Rotas.entrar));
    await tester.pumpAndSettle();
    expect(rotaAtual(tester), Rotas.inicio);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('/cadastro/confirmar sem e-mail pendente vai para /entrar', (
    tester,
  ) async {
    await abrirAuth(tester, Rotas.confirmarEmailCompleto);
    expect(rotaAtual(tester), Rotas.entrar);
  });

  group('perfil e nome', () {
    testWidgets('logado com o perfil carregando fica em /carregando', (
      tester,
    ) async {
      final perfis = PerfilServiceFalso();
      await tester.pumpWidget(
        appDeTeste(Rotas.inicio, perfis: perfis, perfilCarregando: true),
      );
      await tester.pump();
      expect(rotaAtual(tester), Rotas.carregando);
      expect(find.byType(CarregandoConta), findsOneWidget);

      perfis.liberar();
      await tester.pumpAndSettle();
      expect(rotaAtual(tester), Rotas.inicio);
    });

    for (final rota in [Rotas.inicio, Rotas.herois]) {
      testWidgets('sem nome em $rota vai para /bem-vindo', (tester) async {
        await tester.pumpWidget(appDeTeste(rota, perfilSemNome: true));
        await tester.pumpAndSettle();
        expect(rotaAtual(tester), Rotas.bemVindo);
        expect(find.byType(EscolherNome), findsOneWidget);
      });
    }

    testWidgets('com nome em /bem-vindo vai para /inicio', (tester) async {
      await tester.pumpWidget(appDeTeste(Rotas.bemVindo));
      await tester.pumpAndSettle();
      expect(rotaAtual(tester), Rotas.inicio);
    });

    testWidgets('o GoRouter é o mesmo depois do perfil mudar', (tester) async {
      await tester.pumpWidget(appDeTeste(Rotas.inicio));
      await tester.pumpAndSettle();
      final contexto = tester.element(find.byType(Home));
      final antes = GoRouter.of(contexto);

      final usuario = contexto.read<UsuarioProvider>();
      await usuario.atualizar(
        usuario.usuario.copyWith(magia: SistemaMagia.pontos),
      );
      await tester.pumpAndSettle();

      expect(
        identical(GoRouter.of(tester.element(find.byType(Home))), antes),
        isTrue,
      );
    });
  });

  testWidgets('o callback grimorio:// do login não troca de tela', (
    tester,
  ) async {
    await tester.pumpWidget(appDeTeste(Rotas.herois));
    await tester.pumpAndSettle();

    await tester.binding.handlePushRoute('${Rotas.callbackAuth}?code=abc');
    await tester.pumpAndSettle();

    expect(rotaAtual(tester), Rotas.herois);
    expect(find.text('Página não encontrada'), findsNothing);
  });

  group('redirecionarAuth', () {
    (AuthProvider, UsuarioProvider) criar(AuthServiceFalso service) {
      final auth = AuthProvider(service);
      final usuario = UsuarioProvider(auth: auth, perfis: PerfilServiceFalso());
      addTearDown(() {
        usuario.dispose();
        auth.dispose();
      });
      return (auth, usuario);
    }

    test('logado recuperando senha fica em /recuperar-senha', () async {
      final service = AuthServiceFalso(logado: false);
      final (auth, usuario) = criar(service);

      await auth.confirmarCodigoSenha(usuarioMock.email, service.codigoCerto);
      expect(auth.logado, isTrue);
      expect(redirecionarAuth(auth, usuario, Rotas.recuperarSenha), isNull);

      await auth.trocarSenha('nova1234');
      expect(
        redirecionarAuth(auth, usuario, Rotas.recuperarSenha),
        Rotas.inicio,
      );
    });

    test('com e-mail pendente abre o confirmar', () async {
      final (auth, usuario) = criar(AuthServiceFalso(logado: false));
      await auth.cadastrar('Lia', 'lia@email.com', 'abcd1234');
      expect(
        redirecionarAuth(auth, usuario, Rotas.confirmarEmailCompleto),
        isNull,
      );
    });

    test('deslogado em /carregando e /bem-vindo vai para /entrar', () {
      final (auth, usuario) = criar(AuthServiceFalso(logado: false));
      for (final rota in [Rotas.carregando, Rotas.bemVindo]) {
        expect(redirecionarAuth(auth, usuario, rota), Rotas.entrar);
      }
    });
  });
}
