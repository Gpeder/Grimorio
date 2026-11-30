import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_images.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/model/missao.dart';
import 'package:grimorio/widgets/appcard.dart';
import 'package:grimorio/widgets/image_frame.dart';
import 'package:grimorio/widgets/square_leading_row.dart';

// missao em destaque; embaixo o objetivo atual ou a descricao
class MissaoAtivaCard extends StatelessWidget {
  const MissaoAtivaCard({super.key, required this.missao, this.objetivo});

  final Missao missao;
  final String? objetivo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final objetivo = this.objetivo?.trim() ?? '';
    final texto = objetivo.isNotEmpty ? objetivo : missao.descricao;

    return SliverToBoxAdapter(
      child: AppCard(
        child: SquareLeadingRow(
          gap: AppSpacing.medium,
          leading: const ImageFrame(imagePath: AppImages.pergMissao),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              Text(
                'MISSÃO ATIVA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.alerta,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                missao.titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (texto.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  texto,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
