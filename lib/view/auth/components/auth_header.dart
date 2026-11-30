import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_images.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/widgets/image_bg.dart';
import 'package:pixelarticons/pixel.dart';

// castelo no topo com titulo e subtitulo
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.titulo,
    required this.subtitulo,
    this.onVoltar,
  });

  final String titulo;
  final String subtitulo;
  final VoidCallback? onVoltar;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final topo = MediaQuery.paddingOf(context).top;
    final onVoltar = this.onVoltar;

    return ImageBg(
      imagePath: AppImages.bgCastelo,
      height: 150 + topo,
      overlayOpacity: 0.4,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.large,
        topo + AppSpacing.medium,
        AppSpacing.large,
        AppSpacing.medium,
      ),
      child: Stack(
        children: [
          if (onVoltar != null)
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                tooltip: 'Voltar',
                onPressed: onVoltar,
                icon: const Icon(Pixel.arrowleft),
              ),
            ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitulo,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
