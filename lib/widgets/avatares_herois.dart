import 'package:flutter/material.dart';
import 'package:grimorio/model/personagem.dart';
import 'package:grimorio/widgets/avatar_circle.dart';

// retratos dos herois um por cima do outro
class AvataresHerois extends StatelessWidget {
  const AvataresHerois({super.key, required this.herois});

  final List<Personagem> herois;

  static const _raio = 14.0;
  static const _passo = 20.0;

  @override
  Widget build(BuildContext context) {
    if (herois.isEmpty) return const SizedBox.shrink();
    final lado = _raio * 2 + 4;

    return SizedBox(
      height: lado,
      width: lado + _passo * (herois.length - 1),
      child: Stack(
        children: [
          for (var i = 0; i < herois.length; i++)
            Positioned(
              left: _passo * i,
              child: AvatarCircle(imagePath: herois[i].retrato, radius: _raio),
            ),
        ],
      ),
    );
  }
}
