import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_images.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/model/campanha.dart';
import 'package:grimorio/widgets/image_bg.dart';
import 'package:grimorio/widgets/progress_bar.dart';

// campanha do heroi ativo; o card todo abre a campanha
class CampanhaAtiva extends StatelessWidget {
  const CampanhaAtiva({super.key, required this.campanha, required this.onTap});

  final Campanha campanha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = campanha;
    final sessao = switch (c) {
      Campanha(sessaoAtual: 0) => 'Ainda sem sessões',
      Campanha(emSessao: true) => 'Sessão ${c.sessaoAtual} · em andamento',
      _ => 'Sessão ${c.sessaoAtual}',
    };

    return SliverToBoxAdapter(
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          border: Border.all(color: AppColors.secondary, width: 1.5),
        ),
        child: Stack(
          children: [
            ImageBg(
              imagePath: c.capa ?? AppImages.bg2,
              overlayOpacity: 0.68,
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    'Continuar campanha',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.alerta,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    c.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (c.capitulo.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      c.capitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.small),
                  ProgressBar(
                    value: c.progresso * 100,
                    max: 100,
                    height: 6,
                    showText: false,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    sessao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: c.emSessao
                          ? AppColors.sucesso
                          : AppColors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            // toque no card todo
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
