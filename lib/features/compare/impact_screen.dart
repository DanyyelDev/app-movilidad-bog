import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/data/app_state.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/sheets.dart';
import '../prudencia/prudencia_ui.dart';
import '../vehicles/tco.dart';

class _T {
  static const title = 'Calculadora de impacto';
  static const intro = 'Compara cuánto CO₂ y energía gasta un mismo trayecto en cada modo.';
  static const distance = 'Distancia del trayecto';
  static const occupants = 'Personas en el carro';
  static const fuel = 'Tipo de carro';
  static const gasoline = 'Gasolina';
  static const electric = 'Eléctrico';
  static const moto = 'Incluir moto';
  static const co2 = 'CO₂ por persona';
  static const energy = 'Energía por persona';
  static const formula = 'Ver fórmula';
  static const formulaTitle = 'Así lo calculamos';
  static const formulaText = 'E = d × FE ÷ O\nEn = d × CE ÷ O\n\nd: distancia (km)\nFE: factor de emisión (g CO₂/km)\nCE: consumo de energía (MJ/km)\nO: ocupación (personas)';
  static const formulaNote = 'Los factores vienen de la configuración de la Secretaría. Los marcados como ejemplo se reemplazan por los oficiales.';
  static String vsCar(String g) => 'Ir en transporte público en lugar de carro evita $g por trayecto.';
}

class ImpactScreen extends StatefulWidget {
  const ImpactScreen({super.key});

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  double _km = 8;
  double _occ = 1;
  CarFuel _fuel = CarFuel.gasoline;
  bool _moto = true;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final cfg = AppScope.of(context).config;
    final rows = ImpactCalculator(cfg).compute(km: _km, carOccupants: _occ, fuel: _fuel, includeMoto: _moto);
    final maxG = rows.map((r) => r.gCo2).fold<double>(1, math.max);
    final maxMj = rows.map((r) => r.mj).fold<double>(0.1, math.max);
    final car = rows.last.gCo2;
    final transit = rows.firstWhere((r) => r.label == 'Transporte público').gCo2;

    return Scaffold(
      appBar: AppBar(title: const Text(_T.title), actions: const [PrudenciaHeaderButton(contextLabel: 'Calculadora de impacto')]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          Padding(padding: const EdgeInsets.all(Sp.margin), child: Text(_T.intro, style: context.tt.bodyLarge)),
          _slider(_T.distance, formatKm(_km), _km, 1, 40, 39, (v) => setState(() => _km = v)),
          _slider(_T.occupants, formatDecimal(_occ, 0), _occ, 1, 5, 4, (v) => setState(() => _occ = v)),
          Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, Sp.s), child: Text(_T.fuel, style: context.tt.titleSmall)),
          ChipWrap(children: [
            AppChip(label: _T.gasoline, selected: _fuel == CarFuel.gasoline, onTap: () => setState(() => _fuel = CarFuel.gasoline)),
            AppChip(label: _T.electric, selected: _fuel == CarFuel.electric, onTap: () => setState(() => _fuel = CarFuel.electric)),
            AppChip(label: _T.moto, icon: Icons.two_wheeler_rounded, selected: _moto, onTap: () => setState(() => _moto = !_moto)),
          ]),
          const SizedBox(height: Sp.l),
          NoticeBox(text: _T.vsCar(formatCo2(math.max(0, car - transit))), kind: NoticeKind.lime, icon: Icons.eco_rounded),
          SectionTitle(_T.co2),
          for (final r in rows) _Bar(label: r.label, icon: r.mode.icon, color: r.mode.color(c), value: r.gCo2 / maxG, text: formatCo2(r.gCo2)),
          SectionTitle(_T.energy),
          for (final r in rows) _Bar(label: r.label, icon: r.mode.icon, color: r.mode.color(c), value: r.mj / maxMj, text: '${formatDecimal(r.mj, 1)} MJ'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: LinkButton(
              label: _T.formula,
              icon: Icons.functions_rounded,
              onPressed: () => showAppSheet<void>(
                context,
                title: _T.formulaTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_T.formulaText, style: context.tt.bodyMedium!.copyWith(fontFamily: 'monospace')),
                    const SizedBox(height: Sp.m),
                    for (final r in rows) Text('${r.label}: ${r.formula}', style: context.meta),
                    const SizedBox(height: Sp.m),
                    Text(_T.formulaNote, style: context.meta),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slider(String label, String value, double v, double min, double max, int div, ValueChanged<double> on) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Expanded(child: Text(label, style: context.tt.titleSmall)), Text(value, style: context.figure(16))]),
            Slider(value: v, min: min, max: max, divisions: div, label: value, onChanged: on),
          ],
        ),
      );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.icon, required this.color, required this.value, required this.text});

  final String label;
  final IconData icon;
  final Color color;
  final double value;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      label: '$label: $text',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.s),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: Sp.s),
            SizedBox(width: 110, child: Text(label, style: context.tt.bodySmall, maxLines: 2)),
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) => Stack(
                  children: [
                    Container(height: 18, decoration: BoxDecoration(color: c.fondoSeccion, borderRadius: BorderRadius.circular(4))),
                    Container(height: 18, width: math.max(2.0, box.maxWidth * value.clamp(0.0, 1.0)), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Sp.s),
            SizedBox(width: 70, child: Text(text, textAlign: TextAlign.right, style: context.figure(13))),
          ],
        ),
      ),
    );
  }
}
