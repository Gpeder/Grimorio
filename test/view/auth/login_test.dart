import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/model/metodo_login.dart';
import 'package:grimorio/service/supabase/auth_erro.dart';
import 'package:grimorio/view/auth/escolher_nome.dart';
import 'package:grimorio/view/auth/login_email.dart';
import 'package:grimorio/view/home/home.dart';

import '../../helpers/auth_falso.dart';
import '../../helpers/auth_teste.dart';
import '../../helpers/perfil_falso.dart';
import '../../helpers/ultimo_login_falso.dart';

void main() {
  Finder seloEm(String chave) => find.descendant(
    of: find.byKey(ValueKey(chave)),
    matching: find.text('Último usado'),
  );

  testWidgets('mostra os três jeitos de entrar e nada de título', (
    tester,
  ) async {
    await abrirAuth(tester, Rotas.entrar);

    expect(find.text('Continuar com Apple'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Continuar com e-mail'), findsOneWidget);
    expect(find.bySemanticsLabel('Grimório'), findsOneWidget);
    expect(find.text('Sua mesa, sem papel'), findsNothing);
    expect(find.text('Criar conta'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('sem login salvo não mostra o selo', (tester) async {
    await abrirAuth(tester, Rotas.entrar);
    expect(find.text('Último usado'), findsNothing);
  });

  for (final metodo in [MetodoLogin.apple, MetodoLogin.google]) {
    testWidgets('último login ${metodo.name} ganha o selo no botão', (
      tester,
    ) async {
      await abrirAuth(
        tester,
        Rotas.entrar,
        ultimoLogin: UltimoLoginFalso(metodo),
      );
      expect(find.text('Último usado'), findsOneWidget);
      expect(seloEm('login-${metodo.name}'), findsOneWidget);
    });
  }

  testWidgets('último login por e-mail põe o selo no link', (tester) async {
    await abrirAuth(
      tester,
      Rotas.entrar,
      ultimoLogin: UltimoLoginFalso(MetodoLogin.email),
    );
    expect(find.text('Último usado'), findsOneWidget);
    expect(seloEm('login-apple'), findsNothing);
    expect(seloEm('login-google'), findsNothing);
  });

  testWidgets('"Continuar com e-mail" abre o login por e-mail', (tester) async {
    await abrirAuth(tester, Rotas.entrar);
    await tocarTexto(tester, 'Continuar com e-mail');

    expect(rotaAtual(tester), Rotas.entrarEmailCompleto);
    expect(find.byType(LoginEmail), findsOneWidget);
  });

  for (final (metodo, texto) in [
    (MetodoLogin.apple, 'Continuar com Apple'),
    (MetodoLogin.google, 'Continuar com Google'),
  ]) {
    testWidgets('$texto entra e vira o último login', (tester) async {
      final ultimo = UltimoLoginFalso();
      final auth = await abrirAuth(tester, Rotas.entrar, ultimoLogin: ultimo);
      await tocarTexto(tester, texto);

      expect(
        auth.vezes(
          metodo == MetodoLogin.apple ? 'entrarComApple' : 'entrarComGoogle',
        ),
        1,
      );
      expect(rotaAtual(tester), Rotas.inicio);
      expect(find.byType(Home), findsOneWidget);
      expect(ultimo.salvo, metodo);
    });
  }

  testWidgets('tocar duas vezes rápido chama o Google uma vez', (tester) async {
    final auth = await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(
        logado: false,
        atraso: const Duration(milliseconds: 500),
      ),
    );
    final botao = find.text('Continuar com Google');
    await tester.tap(botao);
    await tester.pump();
    await tester.tap(botao, warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(auth.vezes('entrarComGoogle'), 1);
  });

  testWidgets('falha no Google mostra a mensagem e fica no login', (
    tester,
  ) async {
    final ultimo = UltimoLoginFalso(MetodoLogin.email);
    final auth = await abrirAuth(tester, Rotas.entrar, ultimoLogin: ultimo);
    auth.proximoErro = TipoErroAuth.semConexao;
    await tocarTexto(tester, 'Continuar com Google');

    expect(find.text('Sem conexão. Confira a internet.'), findsOneWidget);
    expect(rotaAtual(tester), Rotas.entrar);
    expect(ultimo.salvo, MetodoLogin.email);
    semErroTecnico();
  });

  testWidgets('rodapé tem os termos e a privacidade', (tester) async {
    await abrirAuth(tester, Rotas.entrar);
    expect(
      textoRico(
        'Ao continuar, você aceita os Termos de uso e a Política de privacidade',
      ),
      findsOneWidget,
    );

    await tester.tapOnText(find.textRange.ofSubstring('Termos de uso'));
    await tester.pump();
    expect(find.text('Termos de uso em breve.'), findsOneWidget);
  });

  testWidgets('Google com perfil sem nome abre "Como quer ser chamado?"', (
    tester,
  ) async {
    await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(logado: false, nomeDoProvedor: 'Bruno Lima'),
      perfis: PerfilServiceFalso.semNome(),
    );
    await tocarTexto(tester, 'Continuar com Google');

    expect(rotaAtual(tester), Rotas.bemVindo);
    expect(find.byType(EscolherNome), findsOneWidget);
    expect(find.text('Como quer ser chamado?'), findsOneWidget);
    expect(find.text('Bruno Lima'), findsOneWidget);
  });

  testWidgets('Google cancelado fica no login sem mensagem', (tester) async {
    final ultimo = UltimoLoginFalso(MetodoLogin.email);
    await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(logado: false, google: ResultadoSocial.cancelado),
      ultimoLogin: ultimo,
    );
    await tocarTexto(tester, 'Continuar com Google');

    expect(rotaAtual(tester), Rotas.entrar);
    expect(find.byType(SnackBar), findsNothing);
    expect(ultimo.salvo, MetodoLogin.email);
    semErroTecnico();
  });

  testWidgets('Apple cancelada fica no login sem mensagem', (tester) async {
    await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(logado: false, apple: ResultadoSocial.cancelado),
    );
    await tocarTexto(tester, 'Continuar com Apple');

    expect(rotaAtual(tester), Rotas.entrar);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Google indisponível pede para usar o e-mail', (tester) async {
    await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(
        logado: false,
        google: const ResultadoSocial.erro(TipoErroAuth.indisponivel),
      ),
    );
    await tocarTexto(tester, 'Continuar com Google');

    expect(
      find.text(
        'Esse jeito de entrar ainda não está disponível. Use o e-mail.',
      ),
      findsOneWidget,
    );
    semErroTecnico();
  });

  testWidgets('no Android também aparece "Continuar com Apple"', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await abrirAuth(tester, Rotas.entrar);
    expect(find.text('Continuar com Apple'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Apple pelo navegador espera a sessão e entra', (tester) async {
    final ultimo = UltimoLoginFalso();
    final auth = await abrirAuth(
      tester,
      Rotas.entrar,
      auth: AuthServiceFalso(
        logado: false,
        apple: ResultadoSocial.peloNavegador,
      ),
      ultimoLogin: ultimo,
    );
    // o botao gira enquanto o navegador esta aberto
    await tester.tap(find.text('Continuar com Apple'));
    await tester.pump();
    await tester.pump();

    expect(rotaAtual(tester), Rotas.entrar);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-apple')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(ultimo.salvo, isNull);

    auth.completarLogin();
    await tester.pumpAndSettle();

    expect(rotaAtual(tester), Rotas.inicio);
    expect(ultimo.salvo, MetodoLogin.apple);
  });

  group('Apple desligada', () {
    testWidgets('só mostra Google e e-mail', (tester) async {
      await abrirAuth(tester, Rotas.entrar, mostrarApple: false);

      expect(find.text('Continuar com Apple'), findsNothing);
      expect(find.text('Continuar com Google'), findsOneWidget);
      expect(find.text('Continuar com e-mail'), findsOneWidget);
    });

    testWidgets('último login pela Apple não deixa selo em nenhum botão', (
      tester,
    ) async {
      await abrirAuth(
        tester,
        Rotas.entrar,
        mostrarApple: false,
        ultimoLogin: UltimoLoginFalso(MetodoLogin.apple),
      );

      expect(find.text('Último usado'), findsNothing);
    });

    testWidgets('o Google continua entrando', (tester) async {
      await abrirAuth(tester, Rotas.entrar, mostrarApple: false);
      await tocarTexto(tester, 'Continuar com Google');
      expect(rotaAtual(tester), Rotas.inicio);
    });
  });
}
