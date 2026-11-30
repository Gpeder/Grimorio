import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:grimorio/app/theme/app_colors.dart';

// "Ao continuar, voce aceita..." com os dois links em dourado
class TermosFooter extends StatefulWidget {
  const TermosFooter({
    super.key,
    required this.onTermos,
    required this.onPrivacidade,
  });

  final VoidCallback onTermos;
  final VoidCallback onPrivacidade;

  @override
  State<TermosFooter> createState() => _TermosFooterState();
}

class _TermosFooterState extends State<TermosFooter> {
  late final _termos = TapGestureRecognizer()..onTap = () => widget.onTermos();
  late final _privacidade = TapGestureRecognizer()
    ..onTap = () => widget.onPrivacidade();

  @override
  void dispose() {
    _termos.dispose();
    _privacidade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.onSurface.withValues(alpha: 0.6));
    final link = estilo?.copyWith(
      color: AppColors.alerta,
      fontWeight: FontWeight.w600,
    );

    return Text.rich(
      TextSpan(
        style: estilo,
        children: [
          const TextSpan(text: 'Ao continuar, você aceita os '),
          TextSpan(text: 'Termos de uso', style: link, recognizer: _termos),
          const TextSpan(text: ' e a '),
          TextSpan(
            text: 'Política de privacidade',
            style: link,
            recognizer: _privacidade,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
