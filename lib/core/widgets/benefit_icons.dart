import 'package:flutter/material.dart';

import '../../features/compare/route_planner.dart';
import '../../l10n/strings.dart';
import '../models/models.dart';
import '../theme/tokens.dart';

/// Tres íconos de beneficio (moneda, corazón con personas, hoja), llenos de
/// 0 a 3 según cuánto se gana frente al carro (guía 7.2).
class BenefitIcons extends StatelessWidget {
  const BenefitIcons({super.key, required this.benefits, this.size = 18});

  final Benefits benefits;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final lv = BenefitLevels.of(benefits);
    Widget one(IconData filled, IconData outline, int level, Color color) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Icon(i < level ? filled : outline, size: size, color: i < level ? color : CT.alpha(c.textoSuave, 0.5)),
          ],
        );
    return Semantics(
      label: S.benefitsA11y(lv.money, lv.people, lv.air),
      excludeSemantics: true,
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          one(Icons.monetization_on_rounded, Icons.monetization_on_outlined, lv.money, c.dark ? c.amarillo : c.amarilloTexto),
          one(Icons.volunteer_activism_rounded, Icons.volunteer_activism_outlined, lv.people, c.rojoTexto),
          one(Icons.eco_rounded, Icons.eco_outlined, lv.air, c.verdeProfundo),
        ],
      ),
    );
  }
}
