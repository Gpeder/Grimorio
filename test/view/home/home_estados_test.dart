import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/service/supabase/banco_erro.dart';
import 'package:grimorio/widgets/estado_carregando.dart';

import '../../fixtures/campanha_mock.dart';
import '../../fixtures/personagem_mock.dart';
import '../../helpers/app_teste.dart';
import '../../helpers/banco_falso.dart';

void main() {
  Future<void> abrir(WidgetTester tester, BancoFalso banco) async {
    tester.view.physicalSize = const Size(1800, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(appDeTeste(Rotas.inicio, banco: banco));
  }

  testWidgets('carregando não mostra PRIMEIRO ACESSO', (tester) async {
    final carga = Completer<void>();
    final banco = BancoFalso(campanhas: const [], personagens: const [])
      ..segurarCarga = carga;
    await abrir(tester, banco);
    await tester.pump();

    expect(find.byType(EstadoCarregando), findsOneWidget);
    expect(find.text('PRIMEIRO ACESSO'), findsNothing);

    carga.complete();
    await tester.pumpAndSettle();
    expect(find.byType(EstadoCarregando), findsNothing);
    expect(find.text('PRIMEIRO ACESSO'), findsOneWidget);
  });

  testWidgets('pronto e vazio mostra PRIMEIRO ACESSO', (tester) async {
    await abrir(tester, BancoFalso(campanhas: const [], personagens: const []));
    await tester.pumpAndSettle();

    expect(find.text('PRIMEIRO ACESSO'), findsOneWidget);
  });

  testWidgets('com 1 herói não mostra PRIMEIRO ACESSO', (tester) async {
    await abrir(
      tester,
      BancoFalso(campanhas: const [], personagens: const [personagemAtivoMock]),
    );
    await tester.pumpAndSettle();

    expect(find.text('PRIMEIRO ACESSO'), findsNothing);
    expect(find.text(personagemAtivoMock.nome), findsWidgets);
  });

  testWidgets('mestre sem herói vê a mesa, não "Nenhum herói ainda"', (
    tester,
  ) async {
    final trono = campanhasMock.where((c) => c.mestreId == 'u_gustavo');
    await abrir(
      tester,
      BancoFalso(campanhas: [...trono], personagens: const [kaelMock]),
    );
    await tester.pumpAndSettle();

    expect(find.text('PRIMEIRO ACESSO'), findsNothing);
    expect(find.text('Nenhum herói ainda'), findsNothing);
    expect(find.text('SUA MESA'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Criar herói'), findsNothing);
  });

  testWidgets('erro na carga mostra "Tentar de novo" e carrega', (
    tester,
  ) async {
    final banco = BancoFalso(campanhas: const [], personagens: const [])
      ..proximoErro = const BancoErro(TipoErroBanco.semConexao);
    await abrir(tester, banco);
    await tester.pumpAndSettle();

    expect(find.text('Sem conexão. Confira a internet.'), findsOneWidget);
    expect(find.text('PRIMEIRO ACESSO'), findsNothing);

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('PRIMEIRO ACESSO'), findsOneWidget);
  });
}
