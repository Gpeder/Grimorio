import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grimorio/app/router/rotas.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/model/personagem.dart';
import 'package:grimorio/view/campaign/mestre/components/codigo_convite.dart';
import 'package:grimorio/widgets/appcard.dart';
import 'package:grimorio/widgets/avatares_herois.dart';
import 'package:grimorio/widgets/etiqueta.dart';

// campanha que o usuario mestra, com o codigo para chamar o grupo
class MesaMestreCard extends StatelessWidget {
  const MesaMestreCard({
    super.key,
    required this.campanha,
    required this.herois,
    required this.totalComoMestre,
    required this.onAbrir,
  });

  final Campanha campanha;
  final List<Personagem> herois;
  final int totalComoMestre;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = campanha;
    final grupo = switch (herois.length) {
      0 => 'Nenhum herói ainda. Mande o código pro grupo.',
      1 => '1 herói',
      final n => '$n heróis',
    };

    return SliverToBoxAdapter(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // papel e sessao
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: [
                const Etiqueta('Mestre', pequena: true, selecionado: true),
                if (c.emSessao)
                  const Etiqueta(
                    'Em sessão',
                    pequena: true,
                    cor: AppColors.sucesso,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'SUA MESA',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.alerta,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            // nome e capitulo
            Text(
              c.nome,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (c.capitulo.isNotEmpty)
              Text(
                c.capitulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.7),
                ),
              ),
            const SizedBox(height: AppSpacing.medium),
            // grupo
            Row(
              children: [
                AvataresHerois(herois: herois),
                if (herois.isNotEmpty) const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Text(
                    grupo,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            CodigoConvite(codigo: c.codigoConvite),
            const SizedBox(height: AppSpacing.medium),
            // acoes
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAbrir,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Abrir mesa', maxLines: 1),
                    ),
                  ),
                ),
                if (totalComoMestre > 1) ...[
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.go(Rotas.campanhas),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Ver todas ($totalComoMestre)',
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
