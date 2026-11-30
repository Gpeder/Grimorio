import 'package:flutter_test/flutter_test.dart';
import 'package:grimorio/controller/campaign/gerenciador_visibilidade.dart';
import 'package:grimorio/model/campanha.dart';

import '../../fixtures/campanha_mock.dart';

void main() {
  final valfenda = campanhasMock.firstWhere(
    (c) => c.id == 'sombras-de-valfenda',
  );
  final druida = valfenda.missoes.firstWhere(
    (m) => m.titulo == 'O Druida Desaparecido',
  );
  const heroi = PapelCampanha.heroi;
  const mestre = PapelCampanha.mestre;
  const vis = GerenciadorVisibilidade();

  group('missoesVisiveis', () {
    test('o herói não vê a missão oculta', () {
      final titulos = vis.missoes(valfenda, heroi).map((m) => m.titulo);
      expect(titulos, isNot(contains('O Altar Profanado')));
      expect(titulos, hasLength(4));
    });

    test('o mestre vê as 5', () {
      expect(vis.missoes(valfenda, mestre), hasLength(5));
    });
  });

  group('entradasVisiveis', () {
    test('herói vê 3, mestre vê 4', () {
      expect(vis.entradas(druida, heroi), hasLength(3));
      expect(vis.entradas(druida, mestre), hasLength(4));
    });

    test('a mais nova vem primeiro', () {
      final ids = vis.entradas(druida, mestre).map((e) => e.id);
      expect(ids, ['dd-4', 'dd-3', 'dd-2', 'dd-1']);
    });
  });

  group('objetivoAtual', () {
    test('para o herói é o último objetivo revelado', () {
      expect(
        vis.objetivoAtual(druida, heroi)?.texto,
        startsWith('Seguir os rastros'),
      );
    });

    test('para o mestre é a entrada oculta', () {
      final atual = vis.objetivoAtual(druida, mestre);
      expect(atual?.revelada, isFalse);
      expect(atual?.texto, startsWith('Descobrir que o culto'));
    });
  });

  group('recompensaVisivel', () {
    test('herói não vê na ativa e vê na concluída', () {
      expect(vis.recompensaVisivel(druida, heroi), isFalse);
      expect(
        vis.recompensaVisivel(
          druida.copyWith(estado: EstadoMissao.concluida),
          heroi,
        ),
        isTrue,
      );
    });

    test('mestre sempre vê', () {
      expect(vis.recompensaVisivel(druida, mestre), isTrue);
    });
  });

  test('npcsVisiveis esconde a Sacerdotisa Ilsa do herói', () {
    expect(vis.npcs(valfenda, heroi).map((n) => n.nome), ['Bram', 'Halvar']);
    expect(vis.npcs(valfenda, mestre), hasLength(3));
  });

  test('podeEditarCampanha só para o mestre', () {
    expect(vis.podeEditarCampanha(mestre), isTrue);
    expect(vis.podeEditarCampanha(heroi), isFalse);
  });

  group('missaoEmDestaque', () {
    Missao missao(
      String id, {
      TipoMissao tipo = TipoMissao.secundaria,
      EstadoMissao estado = EstadoMissao.ativa,
      bool revelada = true,
      int hora = 10,
    }) => Missao(
      id: id,
      campanhaId: valfenda.id,
      titulo: id,
      tipo: tipo,
      estado: estado,
      revelada: revelada,
      atualizadaEm: DateTime(2026, 11, 20, hora),
    );

    Campanha com(List<Missao> missoes) => valfenda.copyWith(missoes: missoes);

    test('o herói não recebe a missão oculta', () {
      final c = com([
        missao('oculta', tipo: TipoMissao.principal, revelada: false),
      ]);
      expect(vis.missaoEmDestaque(c, heroi), isNull);
    });

    test('o mestre recebe a missão oculta', () {
      final c = com([missao('oculta', revelada: false)]);
      expect(vis.missaoEmDestaque(c, mestre)?.id, 'oculta');
    });

    test('principal ganha da secundária mais nova', () {
      final c = com([
        missao('secundaria', hora: 22),
        missao('principal', tipo: TipoMissao.principal, hora: 8),
      ]);
      expect(vis.missaoEmDestaque(c, heroi)?.id, 'principal');
    });

    test('concluída e falha não entram', () {
      final c = com([
        missao(
          'feita',
          tipo: TipoMissao.principal,
          estado: EstadoMissao.concluida,
        ),
        missao(
          'perdida',
          tipo: TipoMissao.principal,
          estado: EstadoMissao.falhou,
        ),
        missao('ativa'),
      ]);
      expect(vis.missaoEmDestaque(c, mestre)?.id, 'ativa');
    });

    test('sem missão ativa é null', () {
      expect(vis.missaoEmDestaque(com(const []), mestre), isNull);
      final c = com([missao('feita', estado: EstadoMissao.concluida)]);
      expect(vis.missaoEmDestaque(c, mestre), isNull);
    });

    test('na fixture o herói vê o Druida', () {
      expect(
        vis.missaoEmDestaque(valfenda, heroi)?.titulo,
        'O Druida Desaparecido',
      );
    });
  });
}
