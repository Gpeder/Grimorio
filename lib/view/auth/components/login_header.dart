import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_images.dart';
import 'package:grimorio/app/theme/app_spacing.dart';

// castelo com a lua na largura toda e o logo por cima, embaixo
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, required this.altura});

  final double altura;

  static const _emenda = 48.0;

  @override
  Widget build(BuildContext context) {
    final logo = (altura * 0.4).clamp(72.0, 150.0);

    return SizedBox(
      height: altura,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppImages.loginBg,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.none,
            excludeFromSemantics: true,
          ),
          // garante a emenda com o fundo em qualquer corte
          Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: _emenda,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withValues(alpha: 0),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.large,
            right: AppSpacing.large,
            bottom: AppSpacing.medium,
            child: Image.asset(
              AppImages.logo,
              height: logo,
              filterQuality: FilterQuality.none,
              semanticLabel: 'Grimório',
            ),
          ),
        ],
      ),
    );
  }
}
