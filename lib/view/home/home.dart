import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/controller/campaign/campanhas_provider.dart';
import 'package:grimorio/controller/campaign/gerenciador_campanhas.dart';
import 'package:grimorio/controller/campaign/gerenciador_visibilidade.dart';
import 'package:grimorio/controller/characters/personagens_provider.dart';
import 'package:grimorio/controller/grimoire/estado_lista.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/view/home/components/acoes_menu.dart';
import 'package:grimorio/view/home/components/campanha_ativa.dart';
import 'package:grimorio/view/home/components/home_app_bar.dart';
import 'package:grimorio/view/home/components/missao_ativa_card.dart';
import 'package:grimorio/view/home/components/personagem_ativo_card.dart';
import 'package:grimorio/view/home/components/sem_heroi_card.dart';
import 'package:grimorio/widgets/estado_carregando.dart';
import 'package:grimorio/widgets/estado_erro.dart';
import 'package:grimorio/widgets/estado_vazio.dart';
import 'package:provider/provider.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  static const _espacoEntreSecoes = AppSpacing.large;
  static const _gerenciador = GerenciadorCampanhas();
  static const _visibilidade = GerenciadorVisibilidade();

  // o router escolhe a visao de mestre ou de heroi
  void _abrirCampanha(BuildContext context, Campanha c) => context.pushNamed(
    Rotas.nomeCampanha,
    pathParameters: {Rotas.campanhaId: c.id},
  );

  // missao em destaque com o objetivo que o papel pode ver
  Widget? _missao(Campanha c, PapelCampanha papel) {
    final missao = _visibilidade.missaoEmDestaque(c, papel);
    if (missao == null) return null;
    return MissaoAtivaCard(
      missao: missao,
      objetivo: _visibilidade.objetivoAtual(missao, papel)?.texto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final herois = context.watch<PersonagensProvider>();
    final campanhas = context.watch<CampanhasProvider>();
    final personagem = herois.ativo;

    final secoes = _secoes(context, herois, campanhas);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          HomeAppBar(avatarPath: personagem?.retrato),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.medium,
              AppSpacing.medium,
              AppSpacing.medium,
              0,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                for (var i = 0; i < secoes.length; i++) ...[
                  if (i > 0)
                    const SliverToBoxAdapter(
                      child: SizedBox(height: _espacoEntreSecoes),
                    ),
                  secoes[i],
                ],
              ],
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
        ],
      ),
    );
  }

  // carregando e erro antes; o card de primeiro acesso so com tudo vazio
  List<Widget> _secoes(
    BuildContext context,
    PersonagensProvider herois,
    CampanhasProvider campanhas,
  ) {
    final comErro = [
      if (herois.carregamento == Carregamento.erro) herois.mensagemErro,
      if (campanhas.carregamento == Carregamento.erro) campanhas.mensagemErro,
    ];
    if (comErro.isNotEmpty) {
      return [
        SliverToBoxAdapter(
          child: EstadoErro(
            mensagem: comErro.first ?? 'Algo deu errado. Tente de novo.',
            onTentarDeNovo: () {
              if (herois.carregamento == Carregamento.erro) {
                herois.tentarDeNovo();
              }
              if (campanhas.carregamento == Carregamento.erro) {
                campanhas.tentarDeNovo();
              }
            },
          ),
        ),
      ];
    }

    final pronto =
        herois.carregamento == Carregamento.pronto &&
        campanhas.carregamento == Carregamento.pronto;
    if (!pronto) {
      return const [SliverToBoxAdapter(child: EstadoCarregando())];
    }

    final personagem = herois.ativo;
    if (personagem != null) {
      final campanha = _gerenciador.doHeroi(personagem, campanhas.campanhas);
      return [
        PersonagemAtivoCard(personagem: personagem),
        const AcoesMenu(),
        if (campanha != null) ...[
          CampanhaAtiva(
            campanha: campanha,
            onTap: () => _abrirCampanha(context, campanha),
          ),
          ?_missao(campanha, PapelCampanha.heroi),
        ],
      ];
    }

    if (campanhas.campanhas.isEmpty) {
      return [
        SemHeroiCard(
          onCriarHeroi: () => context.go(Rotas.novoHeroiCompleto),
          onCriarCampanha: () => context.go(Rotas.novaCampanhaCompleto),
        ),
      ];
    }

    // mestre sem heroi proprio
    return [
      SliverToBoxAdapter(
        child: EstadoVazio(
          titulo: 'Nenhum herói ainda',
          acoes: [
            ElevatedButton(
              onPressed: () => context.go(Rotas.novoHeroiCompleto),
              child: const Text('Criar herói'),
            ),
          ],
        ),
      ),
    ];
  }
}
