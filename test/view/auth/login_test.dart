import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/model/metodo_login.dart';
import 'package:grimorio/service/supabase/auth_erro.dart';
import 'package:grimorio/view/auth/login_email.dart';
import 'package:grimorio/view/home/home.dart';

import '../../helpers/auth_falso.dart';
import '../../helpers/auth_teste.dart';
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
}
