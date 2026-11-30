import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_spacing.dart';
import 'package:grimorio/widgets/appcard.dart';
import 'package:grimorio/widgets/etiqueta.dart';

// "Continuar com ..." em borda dupla dourada e cantos retos
class MetodoLoginButton extends StatelessWidget {
  const MetodoLoginButton({
    super.key,
    required this.texto,
    required this.icone,
    required this.onPressed,
    this.ultimoUsado = false,
    this.carregando = false,
  });

  final String texto;
  final IconData icone;
  final VoidCallback? onPressed;
  final bool ultimoUsado;
  final bool carregando;

  static const _alturaMinima = 56.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ativo = onPressed != null;

    final botao = AppCard(
      radius: 0,
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _alturaMinima),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: 24,
                    child: carregando
                        ? Padding(
                            padding: const EdgeInsets.all(2),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.alerta,
                              semanticsLabel: texto,
                            ),
                          )
                        : Icon(icone, size: 24, color: AppColors.alerta),
                  ),
                  const SizedBox(width: AppSpacing.small + 4),
                  Flexible(
                    child: Text(
                      texto,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: ativo,
      child: Opacity(
        opacity: ativo || carregando ? 1 : 0.5,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            botao,
            // selo preso na borda de cima
            if (ultimoUsado)
              const Positioned(
                top: -9,
                right: AppSpacing.medium,
                child: SeloUltimoUsado(),
              ),
          ],
        ),
      ),
    );
  }
}

// "Ultimo usado" com o fundo da tela por tras, para cortar a borda
class SeloUltimoUsado extends StatelessWidget {
  const SeloUltimoUsado({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: Etiqueta('Último usado', pequena: true),
    );
  }
}
