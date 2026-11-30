import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';
import 'package:grimorio/app/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final bool innerBorder;
  final EdgeInsetsGeometry padding;

  // 0 deixa os cantos retos
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.innerBorder = true,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppSpacing.radius,
  });

  static const double _gap = 4;
  static const double _borderWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return Container(
      width: double.infinity,
      padding: innerBorder ? const EdgeInsets.all(_gap) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.secondary, width: _borderWidth),
      ),
      child: innerBorder
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  (radius - _gap).clamp(0, radius),
                ),
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.6),
                  width: _borderWidth,
                ),
              ),
              child: content,
            )
          : content,
    );
  }
}
