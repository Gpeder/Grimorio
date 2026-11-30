import 'package:flutter/material.dart' hide Characters;
import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/app/theme/app_theme.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/model/personagem.dart';
import 'package:grimorio/view/home/components/mesa_mestre_card.dart';
import 'package:grimorio/widgets/avatares_herois.dart';

import '../../fixtures/campanha_mock.dart';
import '../../fixtures/personagem_mock.dart';

void main() {
  final trono = campanhasMock.firstWhere((c) => c.id == 'o-trono-de-cinzas');

  Future<int> abrir(
    WidgetTester tester, {
    Campanha? campanha,
    List<Personagem> herois = const [],
    int total = 1,
  }) async {
    var abriu = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              MesaMestreCard(
                campanha: campanha ?? trono,
                herois: herois,
                totalComoMestre: total,
                onAbrir: () => abriu++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir mesa'));
    return abriu;
  }

  testWidgets('mostra a mesa, o código e abre pelo botão', (tester) async {
    final abriu = await abrir(tester);

    expect(find.text('SUA MESA'), findsOneWidget);
    expect(find.text('Mestre'), findsOneWidget);
    expect(find.text(trono.nome), findsOneWidget);
    expect(find.text(trono.capitulo), findsOneWidget);
    expect(find.text(trono.codigoConvite), findsOneWidget);
    expect(find.text('Em sessão'), findsNothing);
    expect(find.textContaining('Ver todas'), findsNothing);
    expect(find.byTooltip('Gerar novo código'), findsNothing);
    expect(abriu, 1);
  });

  testWidgets('sem heróis pede para mandar o código', (tester) async {
    await abrir(tester);
    expect(
      find.text('Nenhum herói ainda. Mande o código pro grupo.'),
      findsOneWidget,
    );
  });

  testWidgets('conta os heróis no singular e no plural', (tester) async {
    await abrir(tester, herois: const [kaelMock]);
    expect(find.text('1 herói'), findsOneWidget);
    expect(find.byType(AvataresHerois), findsOneWidget);

    await abrir(tester, herois: const [kaelMock, thorgarMock]);
    expect(find.text('2 heróis'), findsOneWidget);
  });

  testWidgets('em sessão e mestre de várias mostra a etiqueta e Ver todas', (
    tester,
  ) async {
    await abrir(tester, campanha: trono.copyWith(emSessao: true), total: 3);
    expect(find.text('Em sessão'), findsOneWidget);
    expect(find.text('Ver todas (3)'), findsOneWidget);
  });

  testWidgets('capítulo vazio some', (tester) async {
    await abrir(tester, campanha: trono.copyWith(capitulo: ''));
    expect(find.text(trono.capitulo), findsNothing);
  });
}
