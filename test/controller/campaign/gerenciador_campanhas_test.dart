import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/controller/campaign/gerenciador_campanhas.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/model/personagem.dart';

import '../../fixtures/campanha_mock.dart';
import '../../fixtures/personagem_mock.dart';

void main() {
  const campanhas = GerenciadorCampanhas();
  final valfenda = campanhasMock.first;
  final druida = valfenda.missoes.first;

  test('heroisDe só pega os da campanha', () {
    final herois = campanhas.heroisDe(valfenda, todosPersonagensMock);
    expect(herois, isNotEmpty);
    expect(herois.every((h) => h.campanhaId == valfenda.id), isTrue);
  });

  test('semCampanha só pega os livres', () {
    final livre = kaelMock.copyWith(id: 'livre');
    final soltos = campanhas.semCampanha([
      personagemAtivoMock,
      Personagem.fromJson({...livre.toJson(), 'campanha_id': null}),
    ]);
    expect(soltos.map((p) => p.id), ['livre']);
  });

  test('camposMissao manda só o que mudou, sem estado nem entradas', () {
    final depois = druida.copyWith(
      revelada: false,
      recompensaXp: 50,
      estado: EstadoMissao.falhou,
      entradas: const [],
    );
    expect(campanhas.camposMissao(druida, depois), {
      'revelada': false,
      'recompensa_xp': 50,
    });
  });

  test('camposEntrada e camposNpc', () {
    final e = druida.entradas.first;
    expect(campanhas.camposEntrada(e, e.copyWith(revelada: false)), {
      'revelada': false,
    });
    final npc = valfenda.npcs.first;
    expect(campanhas.camposNpc(npc, npc.copyWith(revelado: false)), {
      'revelado': false,
    });
  });

  test('trocar e tirar entrada mexem só na missão certa', () {
    final nova = druida.entradas.first.copyWith(texto: 'mudou');
    final c = campanhas.trocarEntrada(valfenda, druida.id, nova);
    expect(campanhas.missao(c, druida.id)!.entradas.first.texto, 'mudou');

    final sem = campanhas.tirarEntrada(c, druida.id, nova.id);
    expect(
      campanhas.missao(sem, druida.id)!.entradas.length,
      druida.entradas.length - 1,
    );
    expect(sem.missoes.length, valfenda.missoes.length);
  });

  group('home', () {
    final trono = campanhasMock.firstWhere((c) => c.id == 'o-trono-de-cinzas');

    test('comoMestre pega só as campanhas em que o usuário é o mestre', () {
      expect(
        campanhas.comoMestre(campanhasMock, 'u_gustavo').map((c) => c.nome),
        ['O Trono de Cinzas'],
      );
      expect(
        campanhas.comoMestre(campanhasMock, 'u_bruno').map((c) => c.nome),
        ['Sombras de Valfenda'],
      );
      expect(campanhas.comoMestre(campanhasMock, ''), isEmpty);
    });

    test('doHeroi acha a campanha pelo campanhaId', () {
      expect(campanhas.doHeroi(personagemAtivoMock, campanhasMock), valfenda);
      expect(campanhas.doHeroi(null, campanhasMock), isNull);
    });

    test('doHeroi sem campanhaId é null', () {
      expect(heroiSemCampanhaMock.campanhaId, isNull);
      expect(campanhas.doHeroi(heroiSemCampanhaMock, campanhasMock), isNull);
    });

    test('doHeroi com campanha fora da lista é null', () {
      expect(campanhas.doHeroi(personagemAtivoMock, [trono]), isNull);
    });

    test('mesaEmDestaque: vazia é null', () {
      expect(campanhas.mesaEmDestaque(const []), isNull);
    });

    test('mesaEmDestaque: a em sessão ganha mesmo sendo a segunda', () {
      final emSessao = trono.copyWith(id: 'outra', emSessao: true);
      final parada = trono.copyWith(emSessao: false);
      expect(campanhas.mesaEmDestaque([parada, emSessao]), emSessao);
      expect(campanhas.mesaEmDestaque([parada]), parada);
    });
  });
}
